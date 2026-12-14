# 定理名と件数を照合し、許可した公理以外への依存や重複があれば失敗させる。
BEGIN {
  while ((getline < "scripts/audited-declarations.txt") > 0)
    if ($1 == suite) allowed[$2] = 1
  close("scripts/audited-declarations.txt")
}
/^'[^']+' / {
  split($0, declaration, "'")
  if (!(declaration[2] in allowed) || seen[declaration[2]]++) invalid = 1
}
/^'[^']+' does not depend on any axioms$/ { next }
/^'[^']+' depends on axioms: \[[^]]+\]$/ {
  sub(/^.* depends on axioms: \[/, "")
  sub(/\]$/, "")
  count = split($0, names, ", ")
  for (i = 1; i <= count; i++)
    if (names[i] !~ /^(propext|Classical\.choice|Quot\.sound)$/) invalid = 1
  next
}
{ invalid = 1 }
END { exit (NR != expected || invalid) }
