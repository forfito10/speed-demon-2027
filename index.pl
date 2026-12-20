#!/usr/bin/env perl
# Index: inverted index with positions; answer AND + exact-phrase queries
use strict; use warnings;
my %post; my $doc = 0;
open my $df, '<', $ARGV[0] or die;
while (<$df>) { my $p = 0; for my $w (split) { push @{$post{$w}}, "$doc:$p"; $p++ } $doc++ }
open my $qf, '<', $ARGV[1] or die;
while (<$qf>) {
  my @w = split; next unless @w;
  my %hits;
  if (@w == 1) { my %s; $s{(split /:/)[0]}++ for @{$post{$w[0]}//[]}; print scalar(keys %s),"\n"; next }
  # phrase: positions of first word, check consecutive
  my %pos; for my $i (1..$#w) { $pos{$i}{$_}++ for @{$post{$w[$i]}//[]} }
  my $count = 0; my %seen;
  for my $e (@{$post{$w[0]}//[]}) { my ($d,$p) = split /:/,$e; next if $seen{$d}++;
    my $ok = 1; for my $i (1..$#w) { $ok = 0 unless $pos{$i}{"$d:".($p+$i)} }
    $count++ if $ok; }
  print "$count\n";
}
