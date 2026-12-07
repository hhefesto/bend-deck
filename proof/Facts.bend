import Base
import ../Doc.bend as D

# What pick_one leans on: one fact put in front, or not, by a Bool that is
# whether its kind is k, keeps every fact of kind k.

law put_ok:
  for -k: D.Sort
  for -j: D.Sort
  for -s: String
  for -r: String
  for -rest: List<&2, D.Fact>
  for ih: {D.all_of(k, rest) == True{} : Bool}
  for b: Bool
  for h: {D.sort.eq(k, j) == b : Bool}
  {D.all_of(k, D.pick.put(D.Fact{j, s, r}, rest, b)) == True{} : Bool}

def put_ok(k, j, s, r, rest, ih, b, h):
  match b:
    case True{}:
      %Equal.sym(Bool, D.sort.eq(k, j), True{}, h) : {(_ && D.all_of(k, rest)) == True{} : Bool}
      ih
    case False{}:
      ih
