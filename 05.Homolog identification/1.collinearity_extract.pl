#!/usr/bin/perl
use strict;
use warnings;

# 输入输出文件
my $input_file  = $ARGV[0] || 'all.collinearity';  # 默认输入文件名
my $output_file = $ARGV[1] || 'collinearity_table.tsv';  # 默认输出文件名

# 打开文件
open(IN, '<', $input_file) or die "无法打开输入文件: $!";
open(OUT, '>', $output_file) or die "无法创建输出文件: $!";

my $genome1;
my $genome2;
	
while (<IN>) {
	my $line = $_;
    $line =~ s/\r|\n|\r\n//;

	if ($line =~ /^##/) {
		$genome1 = "";
		$genome2 = "";
		my @row = split(/\s+/,$line);
		my $genome = $row[-2];
		($genome1,$genome2) = split(/&/,$genome);
	}

	else{
		my ($order, $gene1, $gene2, $evalue) = split(/\t/, $line);
		my $out_line1 = $genome1."|".$gene1;
		my $out_line2 = $genome2."|".$gene2;
		if($genome1 =~ /Chr01/ && $genome2 =~ /Chr01/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr02/ && $genome2 =~ /Chr02/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr03/ && $genome2 =~ /Chr03/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr04/ && $genome2 =~ /Chr04/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr05/ && $genome2 =~ /Chr05/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr06/ && $genome2 =~ /Chr06/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr07/ && $genome2 =~ /Chr07/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr08/ && $genome2 =~ /Chr08/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr09/ && $genome2 =~ /Chr09/){print OUT "$out_line1\t$out_line2\t$evalue\n";}
		if($genome1 =~ /Chr10/ && $genome2 =~ /Chr10/){print OUT "$out_line1\t$out_line2\t$evalue\n";}


	}
}
close IN;
close OUT;
