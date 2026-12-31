use strict;use warnings FATAL=>'all';use Kit;use Args;
sub with {my($c,$n)=@_;push @{$c->{v}},missing=>I($n);$c}
# Table 1, printed page 1606, in thousandths. An asterisk stands for p < .05 against the community response.
my %RATE=(substances=>{community=>'0',expressive=>'129*',utilitarian=>'80',theistic=>'-211*'},trouble=>{community=>'0',expressive=>'203*',utilitarian=>'77',theistic=>'-226*'},volunteering=>{community=>'0',expressive=>'-305*',utilitarian=>'-303*',theistic=>'27'});
# Table 2, printed page 1610, in thousandths: expressive, utilitarian, theistic and the joint test.
my %WAVE2=('expressivist'=>[qw(1106*** 876*** 25 ***)],'utilitarian'=>[qw(534** 848*** 205 **)],'theistic'=>[qw(553** 733** 1242*** ***)],'moral relativist'=>[qw(225 -120 -391** ***)],'friends using substances'=>[qw(-9 -81 15),''],'friends in trouble'=>[qw(-6 -172 -67),''],
 'friends volunteering'=>[qw(49 -20 82),''],'friends of the same religion'=>[qw(18 -40 58),''],'adult network closure'=>[qw(-162** -168* 61 **)],'dating'=>[qw(35 34 -150),''],'number of friends'=>[qw(177 270* -28),'']);
sub cut {$_[0]=~/\A(-?\d+)(\**)\z/ or die 'cell';($1,$2)}
run(
'R13.forward'=>sub{my($t,$v,$o)=arity(shift,3);my($view,$other)=(str($v),str($o));need($view ne $other);my @r=map {[str($_->[1]),count($_->[2],5),maybe($_->[3],sub{count(shift,5)})]} keyed($t,4);
 with(compare(map {[$_->[1],$_->[0] eq $view?0:1,$_->[2]]} grep {defined $_->[2]&&($_->[0] eq $view||$_->[0] eq $other)} @r),scalar grep {!defined $_->[2]} @r)},
'R13.reverse'=>sub{my($t,$v)=arity(shift,2);my $view=str($v);my @r=map {[str($_->[1]),count($_->[2],5),maybe($_->[3],\&str)]} keyed($t,4);with(compare(map {[$_->[0],$_->[1]?0:1,$_->[2] eq $view?1:0]} grep {defined $_->[2]} @r),scalar grep {!defined $_->[2]} @r)},
'R13.published'=>sub{my($o,$v,$w)=map {str($_)} arity(shift,3);need(exists $RATE{$o}&&$v ne $w);my $row=$RATE{$o};need(exists $row->{$v}&&exists $row->{$w});my($a1,$m)=cut($row->{$v});my($b1,$n)=cut($row->{$w});
 O(ratio=>R(exp(($a1-$b1)/1000)),differs=>$w eq 'community'?B($m ne ''):$v eq 'community'?B($n ne ''):undef)},
'R13.second'=>sub{my($p)=arity(shift,1);my $k=str($p);need(exists $WAVE2{$k});my($e,$u,$t,$joint)=@{$WAVE2{$k}};my @z=map {my($n,$m)=cut($_);[R($n/1000),S($m)]} $e,$u,$t;O(expressive=>$z[0],utilitarian=>$z[1],theistic=>$z[2],joint=>S($joint))},
);
