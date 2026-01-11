#!/usr/bin/perl
# -*- coding: utf-8 -*-

use strict;
use warnings;
use utf8;
binmode STDOUT, ':encoding(UTF-8)';   # <‑‑ Wichtig!


sub normalize_path {
    my ($p) = @_;
    return $p if $p =~ m{^\.?/};
    return "./$p";
}

my $infile = shift @ARGV
    or die "Aufruf: $0 INPUTFILE > OUTPUTFILE\n";

open my $fh, '<:encoding(UTF-8)', $infile
    or die "Kann $infile nicht öffnen: $!\n";

my @blocks;
my $state = 'expectB';
my $image;
my @verse;

while (my $line = <$fh>) {
    chomp $line;

    if ($state eq 'expectB') {
        if ($line =~ /^B:\s*(.+)$/) {
            $image = $1;
            $state = 'expectT';
        }
        next;
    }

    if ($state eq 'expectT') {
        if ($line =~ /^T:\s*(.*)$/) {
            push @verse, $1;
            $state = 'readingVerse';
        }
        next;
    }

    if ($line =~ /^B:\s*(.+)$/) {
        push @blocks, { image => $image, verse => [@verse] };
        $image = $1;
        @verse = ();
        $state = 'expectT';
        next;
    }

    push @verse, $line;
}

push @blocks, { image => $image, verse => [@verse] } if defined $image && @verse;
close $fh;

foreach my $b (@blocks) {
    print "<<<\n\n";
    my $img = normalize_path($b->{image});
    print "image::${img}[align=\"center\" width=300]\n";  # 🔑 FIX HIER
    print "{bl}\n\n";
    print "[.text-center]\n";
    print "[.lead]\n\n";
    my $verse_txt = join " +\n", @{$b->{verse}};
    $verse_txt =~ s/ \+\n$//;  # entferne das letzte " +\n"
    print "[big]_${verse_txt}_ +\n\n";
}