# The proofs of LAWS.bend. Nothing here is trusted: `bend PROOF.bend` checks
# every def, and `--verdict` again with BendTT's kernel.

import Base
import ./Nav.bend as N
import ./Doc.bend as D
import ./LAWS.bend as Laws
import ./proof/Nat.bend as Pn
import ./proof/Facts.bend as Pf
import ./proof/Sourced.bend as Ps

def Laws.next_count(p):
  match p:
    case N.Pos{l, 0n}:
      {==}
    case N.Pos{l, 1n+q}:
      %Pn.add_succ(l, q) : {1n+_ == 1n+Nat.add(l, 1n+q) : Nat}
      {==}

def Laws.prev_count(p):
  match p:
    case N.Pos{0n, r}:
      {==}
    case N.Pos{1n+k, r}:
      %Pn.add_succ(k, r) : {1n+Nat.add(k, 1n+r) == 1n+_ : Nat}
      {==}

def Laws.first_count(p):
  match p:
    case N.Pos{l, r}:
      {==}

def Laws.last_count(p):
  match p:
    case N.Pos{l, r}:
      %Pn.add_zero(Nat.add(l, r)) : {1n+Nat.add(Nat.add(l, r), 0n) == 1n+_ : Nat}
      {==}

def Laws.walk_count(k, p):
  match k:
    case 0n:
      {==}
    case 1n+j:
      Equal.trans(Nat, N.count(N.walk(j, N.next(p))), N.count(N.next(p)), N.count(p),
        Laws.walk_count(j, N.next(p)), Laws.next_count(p))

def Laws.go_count(p, k):
  Equal.trans(Nat, N.count(N.walk(k, N.first(p))), N.count(N.first(p)), N.count(p),
    Laws.walk_count(k, N.first(p)), Laws.first_count(p))

def Laws.move_count(p, m):
  match m:
    case N.Next{}:
      Laws.next_count(p)
    case N.Prev{}:
      Laws.prev_count(p)
    case N.First{}:
      Laws.first_count(p)
    case N.Last{}:
      Laws.last_count(p)
    case N.Go{k}:
      Laws.go_count(p, k)
    case N.Find{k}:
      Laws.go_count(p, k)
    case N.Whole{}:
      {==}
    case N.Paged{}:
      {==}
    case N.Flip{}:
      {==}
    case N.Stay{}:
      {==}

def Laws.next_prev(l, r):
  {==}

def Laws.prev_next(l, r):
  {==}

def Laws.next_end(l):
  {==}

def Laws.prev_start(r):
  {==}

def Laws.first_index(p):
  match p:
    case N.Pos{l, r}:
      {==}

def Laws.last_after(p):
  match p:
    case N.Pos{l, r}:
      {==}

def Laws.walk_lands(k, l, r):
  match k:
    case 0n:
      {==}
    case 1n+j:
      %Pn.add_succ(j, l) : {N.walk(j, N.Pos{1n+l, Nat.add(j, r)}) == N.Pos{_, r} : N.Pos}
      Laws.walk_lands(j, 1n+l, r)

def Laws.go_lands(k, r, l0, r0, e):
  %Equal.sym(Nat, Nat.add(l0, r0), Nat.add(k, r), e) : {N.walk(k, N.Pos{0n, _}) == N.Pos{k, r} : N.Pos}
  %Pn.add_zero(k) : {N.walk(k, N.Pos{0n, Nat.add(k, r)}) == N.Pos{_, r} : N.Pos}
  Laws.walk_lands(k, 0n, r)

def Laws.go_paged(w, k):
  {==}

def Laws.flip_flip(w):
  match w:
    case True{}:
      {==}
    case False{}:
      {==}

def Laws.find_whole(w, k):
  {==}

def Laws.find_lands(k, r, l0, r0, e):
  Laws.go_lands(k, r, l0, r0, e)

def Laws.find_here(p, w, k):
  {==}

def Laws.here_whole(p):
  {==}

def Laws.whole_route():
  {==}

def Laws.found_find(k):
  {==}

def Laws.found_go(k):
  {==}

def Laws.keys():
  {==}

def Laws.tags():
  {==}

def Laws.routes():
  {==}

def Laws.routes_old():
  {==}

def Laws.pick_all(fs):
  match fs:
    case Nil{}:
      {==}
    case Con{f, rest}:
      match f:
        case D.Fact{k, s, r}:
          %Laws.pick_all(rest) : {D.Fact{k, s, r} <> D.pick(D.SAll{}, rest) == D.Fact{k, s, r} <> _ : List<&2, D.Fact>}
          {==}

def Laws.pick_one(k, fs):
  match fs:
    case Nil{}:
      {==}
    case Con{f, rest}:
      match f:
        case D.Fact{j, s, r}:
          Pf.put_ok(k, j, s, r, D.pick(D.SOne{k}, rest), Laws.pick_one(k, rest), D.sort.eq(k, j), {==})

def Laws.sel_names(s):
  match s:
    case D.SAll{}:
      {==}
    case D.SOne{k}:
      match k:
        case D.KMeasured{}:
          {==}
        case D.KClaimed{}:
          {==}
        case D.KTested{}:
          {==}
        case D.KProved{}:
          {==}
        case D.KOpen{}:
          {==}
        case D.KDecided{}:
          {==}
        case D.KDone{}:
          {==}
        case D.KLead{}:
          {==}

