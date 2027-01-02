use strict;use warnings FATAL=>'all';use Kit;use Args;
my %FORETOLD=('received closeness'=>[2,.025],'given closeness'=>[2,.075],'received consultation'=>[2,.052],'given consultation'=>[2,.141],
 'own closeness'=>[3,.4],'own consultation'=>[3,.777],'conversations'=>[4,.526],'meetings'=>[4,.966]);
# One answer sheet has room for five names.
sub sheet {my $g=graph($_[0],$_[1],1);need(keys %$_<=5) for @$g;$g}
run(
'C04.directions'=>sub{my($w,$o,$t)=arity(shift,3);my @who=names($w);my @away=names($o);my %known=map {$_=>1} @who;my %gone=map {$_=>1} @away;need($known{$_}) for @away;
 my @r=rows($t,3);sheet(\@who,\@r);my(%in,%out);for(@r){my $s=count($_->[2],4);need($s>=1&&!$gone{str($_->[0])});$out{str($_->[0])}+=$s;$in{str($_->[1])}+=$s}
 [map {my $p=$_;[S($p),I($in{$p}//0),$gone{$p}?undef:I($out{$p}//0),B(!grep {$_ ne $p} @away)]} @who]},
'C04.foretell'=>sub{my($m)=arity(shift,1);my $r=$FORETOLD{str($m)};need($r);my($t,$p)=@$r;O(table=>I($t),p=>R($p),significant=>B($p<.05),model=>$p<.05?[map {R($_)} -.103,.046,.902]:undef)},
'C05.waves'=>sub{my($w,$q,$t)=arity(shift,3);my @who=names($w);need(@who>0);my %cell;
 for(rows($q,2)){my($n,$k)=(whole($_->[0]),str($_->[1]));need(!$cell{$k}{$n});$cell{$k}{$n}=[]}
 for(rows($t,4)){my($n,$k)=(whole($_->[0]),str($_->[1]));need($cell{$k}&&$cell{$k}{$n});push @{$cell{$k}{$n}},[@$_[2,3]]}
 my @z;for my $k(by_text(keys %cell)){for my $n(sort {$a<=>$b} keys %{$cell{$k}}){
  my $ties=$cell{$k}{$n};my $g=sheet(\@who,$ties);my @got=(0)x@who;my $both=0;for my $i(0..$#who){for my $j(keys %{$g->[$i]}){$got[$j]++;$both++ if $g->[$j]{$i}}}
  my($top)=sort {$b<=>$a} @got;push @z,[S($k),I($n),I(scalar @$ties),R(@$ties/@who),ratio($both,scalar @$ties),[map {S($_)} by_text(map {$who[$_]} grep {$top&&$got[$_]==$top} 0..$#who)]]}}
 \@z},
'C05.alone'=>sub{my($s,$t)=arity(shift,2);my @r=keyed($s,2);my @who=heads(@r);my @had=map {maybe($_->[1],\&bit)//-1} @r;my $g=sheet(\@who,[rows($t,2)]);
 my %tied;for my $i(0..$#who){for(keys %{$g->[$i]}){$tied{$_}=$tied{$i}=1}}my $pick=sub{my $w=shift;[map {S($who[$_])} grep {!$tied{$_}&&$had[$_]==$w} 0..$#who]};
 O(noProblem=>$pick->(0),withProblem=>$pick->(1),unknown=>$pick->(-1))},
);
