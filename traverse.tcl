# Traverse: Dijkstra with binary heap over flat arrays (Tcl sample showed 26.8x headroom)
proc heap_push {hv dv v d} {
  upvar $hv H $dv D
  lappend H $v; lappend D $d
  set i [expr {[llength $H]-1}]
  while {$i > 0} { set p [expr {($i-1)/2}]
    if {[lindex $D $p] <= [lindex $D $i]} break
    set H [lreplace $H $p $p [lindex $H $i]]; set H [lreplace $H $i $i [lindex $H $p]]
    set D [lreplace $D $p $p [lindex $D $i]]; set D [lreplace $D $i $i [lindex $D $p]]
    set i $p }
}
proc heap_pop {hv dv} {
  upvar $hv H $dv D
  set top [list [lindex $H 0] [lindex $D 0]]
  set last [expr {[llength $H]-1}]
  set H [lreplace $H 0 0 [lindex $H $last]]; set D [lreplace $D 0 0 [lindex $D $last]]
  set H [lrange $H 0 end-1]; set D [lrange $D 0 end-1]
  set n [llength $H]; set i 0
  while {1} { set l [expr {2*$i+1}]; set r [expr {$l+1}]; set m $i
    if {$l<$n && [lindex $D $l]<[lindex $D $m]} {set m $l}
    if {$r<$n && [lindex $D $r]<[lindex $D $m]} {set m $r}
    if {$m==$i} break
    set H [lreplace $H $m $m [lindex $H $i]]; set H [lreplace $H $i $i [lindex $H $m]]
    set D [lreplace $D $m $m [lindex $D $i]]; set D [lreplace $D $i $i [lindex $D $m]]
    set i $m }
  return $top
}
set gf [open [lindex $argv 0] r]
while {[gets $gf line] >= 0} { lassign $line u v w; lappend adj($u) $v $w; lappend adj($v) $u $w }
close $gf
set qf [open [lindex $argv 1] r]
while {[gets $qf line] >= 0} {
  lassign $line s t
  array unset dist; set H {}; set D {}
  set dist($s) 0; heap_push H D $s 0; set ans -1
  while {[llength $H]} {
    lassign [heap_pop H D] u du
    if {[info exists dist($u)] && $du > $dist($u)} continue
    if {$u == $t} { set ans $du; break }
    if {![info exists adj($u)]} continue
    foreach {v w} $adj($u) { set nd [expr {$du+$w}]
      if {![info exists dist($v)] || $nd < $dist($v)} { set dist($v) $nd; heap_push H D $v $nd } }
  }
  puts $ans
}
