#!/usr/bin/env perl
# Ingest baseline-optimized: per-endpoint+hour count, p50/p95/p99, 5xx rate
use strict; use warnings;
my %cnt; my %err; my %lat;
while (<>) {
  my ($h,$ep,$st,$ms) = /T(\d\d):.* GET (\S+) (\d+) (\d+)/ or next;
  my $k = "$ep $h"; $cnt{$k}++; $err{$k}++ if $st >= 500;
  push @{$lat{$k}}, $ms;
}
for my $k (sort keys %cnt) {
  my @s = sort { $a <=> $b } @{$lat{$k}}; my $n = @s;
  my $p = sub { $s[int($_[0]*($n-1))] };
  printf "%s %d %d %d %d %.4f\n", $k, $cnt{$k}, $p->(.5), $p->(.95), $p->(.99), ($err{$k}//0)/$n;
}
