{
  description = "bend-deck: a slide deck as data, drawn as a bend-frp page; its navigation's laws proved";

  inputs = {
    # the pinned Bend (2.0.39, with BendTT for --verdict) and the web layer
    # the library is written on; a deck that takes this flake as an input
    # makes this follow its own bend-frp
    bend-frp.url = "github:hhefesto/bend-frp";
    nixpkgs.follows = "bend-frp/nixpkgs";
  };

  outputs =
    { self, nixpkgs, bend-frp }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      lib = pkgs.lib;
      bend = bend-frp.packages.${system}.bend;
      # the modules a deck imports, and the example deck's
      modules = [
        "Nav"
        "Doc"
        "Page"
        "Claims"
        "examples/Deck"
        "examples/App"
        "examples/Render"
        "examples/Whole"
        "examples/Claims"
        # the browser test (probe/browser.sh runs it)
        "probe/Browser"
      ];
      # run `script` in a writable copy of the source, bend-frp beside it
      # (the library imports ../bend-frp/Web.bend), with bend on PATH
      inSource =
        name: tools: script:
        pkgs.runCommandCC "bend-deck-${name}" { nativeBuildInputs = [ bend ] ++ tools; } ''
          export HOME=$TMPDIR BEND_NO_TELEMETRY=1
          mkdir w
          cp -r ${self} w/bend-deck
          cp -r ${bend-frp} w/bend-frp
          chmod -R u+w w
          cd w/bend-deck
          ${script}
        '';
    in
    {
      packages.${system} = rec {
        # the source, to put beside a Bend program as bend-deck/ (with
        # bend-frp/ beside it)
        default = pkgs.runCommand "bend-deck" { } ''
          cp -r ${self} $out
          chmod u+w $out
          rm -f $out/flake.nix $out/flake.lock
        '';
        # the example deck (examples/), a web directory
        example = inSource "example" [ ] ''
          patchShebangs examples/build.sh
          examples/build.sh $out
          grep -q 'A deck is a value' $out/index.html
        '';
        # every claim of the example deck, with its kind and source
        claims = inSource "claims" [ ] ''
          bend examples/Claims.bend > $out
        '';
        # the package for the Bend hub, as it is published (`bend
        # $(nix build .#hub --print-out-paths)/Deck.bend --publish NAME@VERSION`):
        # the entry (hub/Deck.bend) over the library at bend-deck/ and the two
        # files of bend-frp it imports at bend-frp/, the paths they have beside
        # a deck (the hub takes a file and what it imports, inside the entry's
        # directory), and the LICENSE beside the entry and beside the library
        hub = pkgs.runCommand "bend-deck-hub" { } ''
          mkdir -p $out/bend-deck/proof $out/bend-frp
          cp ${self}/hub/Deck.bend ${self}/LICENSE $out/
          cp ${self}/Nav.bend ${self}/Doc.bend ${self}/Page.bend ${self}/Claims.bend ${self}/LAWS.bend ${self}/PROOF.bend ${self}/LICENSE $out/bend-deck/
          cp ${self}/proof/Nat.bend ${self}/proof/Facts.bend ${self}/proof/Sourced.bend $out/bend-deck/proof/
          cp ${bend-frp}/Web.bend ${bend-frp}/Frp.bend $out/bend-frp/
        '';
      };

      devShells.${system}.default = pkgs.mkShell { packages = [ bend ]; };

      checks.${system} = {
        # the library's laws and the example deck's own, proved: Bend's
        # checker, then BendTT's kernel; the two files at once
        proofs = inSource "proofs" [ ] ''
          bend PROOF.bend --verdict > lib.log 2>&1 &
          bend examples/PROOF.bend --verdict > example.log 2>&1 &
          wait
          for l in lib.log example.log; do
            echo "== $l"
            cat $l
            grep -qx 'ALL PROOFS CHECK' $l
          done
          cat lib.log example.log > $out
        '';
        # every module checks: a process each, all at once
        modules = inSource "modules" [ ] ''
          ${lib.concatMapStrings (m: ''
            bend ${m}.bend --check-only > ${builtins.replaceStrings [ "/" ] [ "_" ] m}.log 2>&1 &
          '') modules}
          wait
          ${lib.concatMapStrings (m: ''
            echo "== ${m}"
            cat ${builtins.replaceStrings [ "/" ] [ "_" ] m}.log
            grep -q 'ALL PROOFS CHECK' ${builtins.replaceStrings [ "/" ] [ "_" ] m}.log
          '') modules}
          touch $out
        '';
        # the example deck builds, and the two ways of writing its HTML
        # (Page.bend's `rendered`, a page at a time, and one W.render of
        # the every-page view) give the same text
        example = inSource "example-same" [ ] ''
          bend examples/Render.bend > a.html &
          bend examples/Whole.bend > b.html &
          wait
          test -s a.html
          cmp a.html b.html
          grep -q 'A deck is a value' ${self.packages.${system}.example}/index.html
          touch $out
        '';
        # the hub's package checks as it will be published: its entry and
        # all it imports (the proofs among them), under --verdict; and it
        # holds nothing but those files and the two LICENSEs
        hub = pkgs.runCommand "bend-deck-hub-check" { nativeBuildInputs = [ bend ]; } ''
          export HOME=$TMPDIR BEND_NO_TELEMETRY=1
          cp -r ${self.packages.${system}.hub} w
          chmod -R u+w w
          cd w
          bend Deck.bend --verdict 2>&1 | tee log
          grep -qx 'ALL PROOFS CHECK' log
          find . -type f ! -name log | sort > ../files
          cat ../files
          test "$(wc -l < ../files)" = 14
          touch $out
        '';
      };
    };
}
