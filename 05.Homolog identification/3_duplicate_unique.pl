#!/usr/bin/perl
# use strict;
use warnings;

# open(IN,"Fva_Fvb.collinearity.duplicate");
# open(IN,"Fva_FchilA.collinearity.duplicate");
# open(IN,"Fva_FvirgA.collinearity.duplicate");
# open(IN,"FchilA_FchilB.collinearity.duplicate");
# open(IN,"FchilA_FchilC.collinearity.duplicate");
# open(IN,"FchilA_FchilD.collinearity.duplicate");
# open(IN,"FvirgA_FvirgB.collinearity.duplicate");
# open(IN,"FvirgA_FvirgC.collinearity.duplicate");
# open(IN,"FvirgA_FvirgD.collinearity.duplicate");
# open(IN,"Fva_Farr1A.collinearity.duplicate");
# open(IN,"Farr1A_Farr1B.collinearity.duplicate");
# open(IN,"Farr1A_Farr1C.collinearity.duplicate");
# open(IN,"Farr1A_Farr1D.collinearity.duplicate");
# open(IN,"osa1_Oalta_C.collinearity.duplicate");
# open(IN,"osa1_Oalta_D.collinearity.duplicate");
# open(IN,"Oalta_C_D.collinearity.duplicate");
# open(IN,"Brassica_rapa_Brassica_napus_A.collinearity.duplicate");
open(IN,"Brassica_rapa_Brassica_napus_C.collinearity.duplicate");
open(OUT,">collinearity.duplicate.unique");

my %save_A2B;
my %save_B2A;

	
while (<IN>) {
	my $line = $_;
	$line =~ s/ //mg;
    $line =~ s/ |\r|\n|\r\n//g;
	my ($A, $B, $evalue) = split(/\t/, $line);
	$save_A2B{$A}{$B} = $evalue;
	$save_B2A{$B}{$A} = $evalue;
}

my %unique_A2B;
foreach my $A2B_A (sort keys %save_A2B){
	my $evalue=1;
	my $B;
	foreach my $A2B_B (sort keys %{$save_A2B{$A2B_A}}){
		if($save_A2B{$A2B_A}{$A2B_B} < $evalue){
			$evalue = $save_A2B{$A2B_A}{$A2B_B};
			$B = $A2B_B;
		}
	}
	$unique_A2B{$A2B_A}{$B} = $save_A2B{$A2B_A}{$B};
}
my %unique_B2A;
foreach my $B2A_B (sort keys %save_B2A){
	my $evalue=1;
	my $A;
	foreach my $B2A_A (sort keys %{$save_B2A{$B2A_B}}){
		if($save_B2A{$B2A_B}{$B2A_A} < $evalue){
			$evalue = $save_B2A{$B2A_B}{$B2A_A};
			$A = $B2A_A;
		}
	}
	$unique_B2A{$B2A_B}{$A} = $save_B2A{$B2A_B}{$A};
}

foreach my $A (sort keys %unique_A2B){
	foreach my $B (sort keys %{$unique_A2B{$A}}){
		if(exists $unique_B2A{$B}{$A}){
			print OUT "$A\t$B\t$unique_A2B{$A}{$B}\n";
		}
		
	}
	
}


close IN;
close OUT;
