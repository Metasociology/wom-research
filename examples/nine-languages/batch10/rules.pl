use strict;use warnings FATAL=>'all';use Kit;use Args;use List::Util qw(max);
sub change {@_?summed(map {($_->[1],-$_->[0])} @_)/@_:undef}
# Deviations from the first value, in units of the largest, about their mean. Large values and very small ones keep their digits.
sub about {my($unit,@d)=@_;my @u=map {$_/$unit} @d;my $m=mean(@u);map {$_-$m} @u}
sub most {max(0,map {abs} @_)}
sub dot {my($p,$q)=@_;summed(map {$p->[$_]*$q->[$_]} 0..$#$p)}
sub correlation {my($x,$y)=@_;my($p,$q)=(most(@$x),most(@$y));return undef unless $p&&$q;my @u=about($p,@$x);my @v=about($q,@$y);dot(\@u,\@v)/(sqrt(dot(\@u,\@u))*sqrt(dot(\@v,\@v)))}
sub slope {my(@x,@y);for my $g(@_){push @x,[map {$_->[0]-$g->[0][0]} @$g];push @y,[map {$_->[1]-$g->[0][1]} @$g]}my $p=most(map {@$_} @x);my $q=most(map {@$_} @y);return undef unless $p;return 0 unless $q;
 my(@xy,@xx);for(0..$#x){my @u=about($p,@{$x[$_]});push @xy,dot(\@u,[map {$_/$q} @{$y[$_]}]);push @xx,dot(\@u,\@u)}summed(@xy)/summed(@xx)*($q/$p)}
my %table=('45-64'=>[42,46,-88,68,4092,396,7054,1000],'65-74'=>[107,60,-37,61,6332,503,6074,882],'75+'=>[37,70,-2,67,8651,480,7774,692]);
run(
'C15.network'=>sub{my($t)=arity(shift,1);my(%seen,@sure,@maybe);for(rows($t,4)){my($role,$k,$who)=map {str($_)} @$_[0..2];need($k eq 'tie'||$k eq 'club');need(!$seen{$role}{$who}++);
  my $n=maybe($_->[3],sub{number($_[0],0,366)});my $often=defined $n&&$n>=($k eq 'tie'?24:12);push @sure,$role if $often;push @maybe,$role if $often||!defined $n}
 my $kinds=sub{my %h=map {$_=>1} @_;scalar keys %h};O(size=>[I(scalar @sure),I(scalar @maybe)],diversity=>[I($kinds->(@sure)),I($kinds->(@maybe))])},
'C15.added'=>sub{my($t)=arity(shift,1);my @g=([],[],[],[]);for(keyed($t,7)){my($d0,$d1,$s0,$s1)=map {whole($_)} @$_[1..4];need($d0<=$s0&&$d1<=$s1);push @{$g[$d1>$d0?0:$d1<$d0||$s1<$s0?3:$s1>$s0?1:2]},[map {number($_)} @$_[5,6]]}
 my @m=map {change(@$_)} @g[0..2];O(newRole=>R(minus($m[0],$m[2])),sameRoles=>R(minus($m[1],$m[2])),other=>I(scalar @{$g[3]}))},
'C15.trajectory'=>sub{my($r,$y)=arity(shift,2);my $d=number($r,0,8);my $s=509+61*number($y,0,6);O(turn=>R($s/152),againstNone=>R($d*($s-76*$d)/1000),yearly=>R((61*$d-491)/1000))},
'C16.items'=>sub{my($t)=arity(shift,1);my @r=map {[map {number($_)} @$_]} rows($t,2);my(@x,@y,@z);my $same=1;
 for(@r){push @x,$_->[0]-$r[0][0];push @y,$_->[1]-$r[0][1];push @z,$x[-1]+$y[-1];$same=0 if exact(map({($_,1)} @$_),map {($_,-1)} @{$r[0]})!=0}O(included=>R($same?undef:correlation(\@x,\@z)),excluded=>R(correlation(\@x,\@y)))},
'C16.apart'=>sub{my($t)=arity(shift,1);my %g;for(keyed($t,8)){push @{$g{str($_->[1])}},[map {number($_)} @$_[2..7]]}
 [map {my $v=$g{$_};my $less=grep {$_->[1]<$_->[0]&&$_->[3]<$_->[2]} @$v;[S($_),(map {my $k=$_;R(change(map {[@$_[$k,$k+1]]} @$v))} 0,2,4),R($less/@$v)]} by_text(keys %g)]},
'C16.fixed'=>sub{my($t)=arity(shift,1);my(%g,@all);for(rows($t,3)){my $v=[map {number($_)} @$_[1,2]];push @{$g{str($_->[0])}},$v;push @all,$v}
 my @g=map {$g{$_}} by_text(keys %g);O(within=>R(slope(@g)),pooled=>R(slope(\@all)),repeated=>I(scalar grep {@$_>1} @g))},
'C16.periods'=>sub{my($g)=arity(shift,1);my $v=$table{str($g)};need($v);my $p=sub{[map {R($_/1e4)} @$v[$_[0],$_[0]+1]]};O(socializing=>[$p->(0),$p->(2)],loneliness=>[$p->(4),$p->(6)],change=>R(($v->[6]-$v->[4])/1e4))},
);
