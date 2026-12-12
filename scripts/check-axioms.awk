# Accept only the expected number of declarations and the standard kernel axioms.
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
