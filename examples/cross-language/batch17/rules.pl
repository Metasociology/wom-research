use strict;use warnings FATAL=>'all';use Kit;use Args;
# Number of shortest paths from the person with distances d.
sub ways {my($g,$d)=@_;my %c;for my $j(sort {$d->{$a}<=>$d->{$b}} keys %$d){$c{$j}=$d->{$j}?0:1;$c{$j}+=$c{$_} for grep {$d->{$_}==$d->{$j}-1} keys %{$g->[$j]}}\%c}
run(
'F15.act'=>sub{my($w,$o,$l,$u,$b,$f,$i)=arity(shift,7);my @who=by_text(names($w));my $m=at_name(\@who,$b);my($old,$now,$hidden,$met)=map {graph(\@who,[rows($_,2)])} $o,$l,$u,$i;
 for my $p(0..$#who){need(!$old->[$p]{$_}&&$p!=$m&&$_!=$m) for keys %{$hidden->[$p]},keys %{$met->[$p]};need(!%{$met->[$p]}||$old->[$m]{$p})}
 my %passed;for(rows($f,3)){my($p,$q,$v)=map {at_name(\@who,$_)} @$_;need($v==$m&&$p!=$q&&$old->[$m]{$p}&&$old->[$m]{$q});$passed{"$p $q"}=$passed{"$q $p"}=1}
 my(@pairs,$before,$after);$before=$after=0;for my $p(0..$#who){for my $q($p+1..$#who){$after++ if $now->[$m]{$p}&&$now->[$m]{$q}&&!$now->[$p]{$q};next unless $old->[$m]{$p}&&$old->[$m]{$q}&&!$old->[$p]{$q};$before++ unless $hidden->[$p]{$q};
  my $k=$hidden->[$p]{$q}?'undetermined':$now->[$p]{$q}?$met->[$p]{$q}?'catalyst':'closed without record':$met->[$p]{$q}?'introduced, no tie yet':$passed{"$p $q"}?'middleman':'position only';push @pairs,[S($who[$p]),S($who[$q]),S($k)]}}
 O(pairs=>\@pairs,before=>I($before),after=>I($after))},
'F15.depend'=>sub{my($w,$t,$b)=arity(shift,3);my @who=names($w);my $g=graph(\@who,[rows($t,2)]);my $m=at_name(\@who,$b);my $dm=steps($g,$m);my $cm=ways($g,$dm);my %rest=map {$_=>1} grep {$_!=$m} 0..$#who;my @through;my $lost=0;
 for my $p(keys %rest){my $d=steps($g,$p);my $c=ways($g,$d);my $cut=steps($g,$p,\%rest);for my $q(grep {$_<$p&&$_!=$m} keys %$d){push @through,$c->{$m}*$cm->{$q}/$c->{$q} if exists $d->{$m}&&$d->{$m}+$dm->{$q}==$d->{$q};$lost++ unless exists $cut->{$q}}}
 O(through=>R(summed(@through)),lost=>I($lost))},
'F15.sides'=>sub{my($w,$t,$f)=arity(shift,3);my @r=keyed($w,2);my @who=heads(@r);my @side=map {str($_->[1])} @r;my @ties=rows($t,2);my $g=graph(\@who,\@ties);my(%broker,%n);my $add=sub{my($p,$q,$k)=@_;($p,$q)=by_text(@side[$p,$q]);return if $p eq $q;$n{$p}{$q}//=[0,0];$n{$p}{$q}[$k]++};
 for(rows($f,3)){my($p,$q,$m)=map {at_name(\@who,$_)} @$_;need($p!=$q&&$g->[$m]{$p}&&$g->[$m]{$q});$broker{$m}=1;$add->($p,$q,0)}for(@ties){my($p,$q)=map {at_name(\@who,$_)} @$_;$add->($p,$q,1) unless $broker{$p}||$broker{$q}}
 [map {my $p=$_;map {[S($p),S($_),map {I($_)} @{$n{$p}{$_}}]} by_text(keys %{$n{$p}})} by_text(keys %n)]},
# Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
'F15.trust'=>sub{my($t)=arity(shift,1);my @r=map {[bit($_->[1]),bit($_->[2]),number($_->[3])]} keyed($t,4);my $at=sub{my($g,$c)=@_;mean(map {$_->[2]-$r[0][2]} grep {$_->[0]==$g&&$_->[1]==$c} @r)};
 my($close,$loose)=map {minus($at->(1,$_),$at->(0,$_))} 1,0;O(cohesive=>R($close),loose=>R($loose),difference=>R(minus($close,$loose)))},
);
