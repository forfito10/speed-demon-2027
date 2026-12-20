# Traverse: bidirectional Dijkstra, array heaps. Random graphs have small diameter,
# so meeting in the middle cuts explored nodes by an order of magnitude vs one-way.
set gf [open [lindex $argv 0] r]
while {[gets $gf line] >= 0} { lassign $line u v w; lappend adj($u) $v $w; lappend adj($v) $u $w }
close $gf

proc push {hn_ H_ D_ v d} {
  upvar $hn_ hn $H_ H $D_ D
  set H($hn) $v; set D($hn) $d; set i $hn; incr hn
  while {$i > 0} { set p [expr {($i-1)/2}]
    if {$D($p) <= $D($i)} break
    set tv $H($i); set H($i) $H($p); set H($p) $tv
    set td $D($i); set D($i) $D($p); set D($p) $td
    set i $p }
}
proc pop {hn_ H_ D_} {
  upvar $hn_ hn $H_ H $D_ D
  set u $H(0); set du $D(0); incr hn -1
  if {$hn > 0} { set H(0) $H($hn); set D(0) $D($hn); set i 0
    while {1} { set l [expr {2*$i+1}]; set r [expr {$l+1}]; set m $i
      if {$l<$hn && $D($l)<$D($m)} {set m $l}
      if {$r<$hn && $D($r)<$D($m)} {set m $r}
      if {$m==$i} break
      set tv $H($i); set H($i) $H($m); set H($m) $tv
      set td $D($i); set D($i) $D($m); set D($m) $td
      set i $m } }
  return [list $u $du]
}

set qf [open [lindex $argv 1] r]
while {[gets $qf line] >= 0} {
  lassign $line s t
  if {$s == $t} { puts 0; continue }
  array unset df; array unset db; array unset Hf; array unset Df; array unset Hb; array unset Db
  set nf 0; set nb 0
  set df($s) 0; push nf Hf Df $s 0
  set db($t) 0; push nb Hb Db $t 0
  set best -1
  while {$nf > 0 && $nb > 0} {
    # expand smaller frontier top
    if {$Df(0) <= $Db(0)} {
      lassign [pop nf Hf Df] u du
      if {[info exists df($u)] && $du > $df($u)} continue
      if {$best >= 0 && $du + $Db(0) >= $best} break
      if {[info exists db($u)]} { set c [expr {$du + $db($u)}]; if {$best<0 || $c<$best} {set best $c} }
      if {![info exists adj($u)]} continue
      foreach {v w} $adj($u) { set nd [expr {$du+$w}]
        if {![info exists df($v)] || $nd < $df($v)} { set df($v) $nd; push nf Hf Df $v $nd
          if {[info exists db($v)]} { set c [expr {$nd + $db($v)}]; if {$best<0 || $c<$best} {set best $c} } } }
    } else {
      lassign [pop nb Hb Db] u du
      if {[info exists db($u)] && $du > $db($u)} continue
      if {$best >= 0 && $du + $Df(0) >= $best} break
      if {[info exists df($u)]} { set c [expr {$du + $df($u)}]; if {$best<0 || $c<$best} {set best $c} }
      if {![info exists adj($u)]} continue
      foreach {v w} $adj($u) { set nd [expr {$du+$w}]
        if {![info exists db($v)] || $nd < $db($v)} { set db($v) $nd; push nb Hb Db $v $nd
          if {[info exists df($v)]} { set c [expr {$nd + $df($v)}]; if {$best<0 || $c<$best} {set best $c} } } }
    }
  }
  puts $best
}
