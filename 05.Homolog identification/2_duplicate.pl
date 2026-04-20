#!/usr/bin/perl
# use strict;
use warnings;

open(IN,"combine.collinearity.info");
open(OUT,">combine.collinearity.duplicate");
open(OUT2,">combine.collinearity.Rmduplicate");

my %save;
my %Fva_line;
my %Fvb_line;
my %duplicate;

	
while (<IN>) {
	my $line = $_;
    $line =~ s/ |\r|\n|\r\n//g;
	$save{$line} = 1;
	my ($Fva, $Fvb, $evalue) = split(/\t/, $line);
	$evalue =~ s/ //mg;
	if(exists $Fva_line{$Fva}){
		$duplicate{$Fva_line{$Fva}} = 1;
		$duplicate{$line} = 1;
	}
	if(exists $Fvb_line{$Fvb}){
		$duplicate{$Fvb_line{$Fvb}} = 1;
		$duplicate{$line} = 1;
	}
	else{
		$Fva_line{$Fva} = $line;
		$Fvb_line{$Fvb} = $line;
	}
}

foreach my $lines (sort keys %save){
	if(exists $duplicate{$lines}){next;}
	else{
		print OUT2 "$lines\n";
	}
}

foreach my $lines (sort keys %duplicate){
	print OUT "$lines\n";
}

close IN;
close OUT;
