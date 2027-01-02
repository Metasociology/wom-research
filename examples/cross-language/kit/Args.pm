# Domain checks, graphs and comparisons that the argument rules share. Graphs are lists of hashes of indices.
package Args;
use strict;use warnings FATAL=>'all';use Kit;use Exporter 'import';
our @EXPORT=qw(number whole share rows keyed names heads graph steps components mean minus compare jointly summed exact written at_name maybe run by_text);
sub number {my($v,$lo,$hi)=@_;my $d=real($v);need($d>=($lo//-1e9)&&$d<=($hi//1e9));$d}
sub whole {count($_[0],1000000)}
sub share {number($_[0],0,1)}
sub maybe {my($v,$f)=@_;isnull($v)?undef:$f->($v)}
sub rows {my($x,$n)=@_;map {[arity($_,$n)]} lst($x)}
sub heads {map {str($_->[0])} @_}
sub keyed {my @r=rows(@_);uniq(heads(@r));@r}
sub names {my @s=map {str($_)} lst($_[0]);uniq(@s);@s}
sub by_text {sort {$a cmp $b} @_}
sub at_name {my($names,$v)=@_;my $s=str($v);for my $i(0..$#$names){return $i if $names->[$i] eq $s}need(0)}
sub graph {my($names,$ties,$directed)=@_;my @g=map {{}} @$names;
 for my $t(@$ties){my($i,$j)=map {at_name($names,$_)} @$t[0,1];need($i!=$j&&!$g[$i]{$j});$g[$i]{$j}=1;$g[$j]{$i}=1 unless $directed}\@g}
sub steps {my($g,$s,$in)=@_;my %d=($s=>0);my @q=($s);while(@q){my $i=shift @q;for my $j(keys %{$g->[$i]}){next if exists $d{$j}||$in&&!$in->{$j};$d{$j}=$d{$i}+1;push @q,$j}}\%d}
sub components {my($g,$in)=@_;my(%seen,@out);for my $i(0..$#$g){next if $seen{$i}||!$in->{$i};my @c=sort {$a<=>$b} keys %{steps($g,$i,$in)};$seen{$_}=1 for @c;push @out,\@c}@out}
# Neumaier's sum. It keeps the digits that a small number loses beside a large one.
sub summed {my($s,$c)=(0,0);for my $v(@_){my $t=$s+$v;$c+=abs($s)>=abs($v)?$s-$t+$v:$v-$t+$s;$s=$t}$s+$c}
# Takes x1, y1, x2, y2 and so on. Gives x1*y1 + x2*y2 + ..., with every number as the shortest decimal that stands for it, rounded once at the end. So .3 - .2 - .1 is zero.
sub written {my $x=abs shift;for my $p(0..16){my $s=sprintf "%.${p}e",$x;next if $p<16&&$s!=$x;my($m,$e)=split /e/,$s;$m=~tr/.//d;return ($e-$p,reverse split //,$m)}}
sub exact {my @z=(0)x800;while(@_){my($x,$y)=splice @_,0,2;my($p,@p)=written($x);my($q,@q)=written($y);my $w=($x<0)!=($y<0)?-1:1;for my $i(0..$#p){$z[760+$p+$q+$i+$_]+=$w*$p[$i]*$q[$_] for 0..$#q}}
 my $carry=sub{for my $k(0..798){my $r=$z[$k]%10;$z[$k+1]+=($z[$k]-$r)/10;$z[$k]=$r}};$carry->();my $sign='';if($z[799]<0){$_=-$_ for @z;$carry->();$sign='-'}
 my $s=join '',reverse @z;$s=~s/^0+//;return 0 if $s eq '';my $n=length $s;0+($sign.substr($s,0,1).'.'.substr($s.('0'x25),1,24).'e'.($n-761))}
sub mean {@_?summed(@_)/@_:undef}
sub minus {defined $_[0]&&defined $_[1]?$_[0]-$_[1]:undef}
# Rows of [stratum, first or second group, outcome]. The gap within strata is weighted by their size.
sub compare {my(%c,@all);for(@_){my($s,$g,$y)=@$_;push @{$c{$s}[$g]},$y;push @{$all[$g]},$y}
 my($n,$k)=(0,0);my @part;for my $c(map {$c{$_}} sort keys %c){next unless $c->[0]&&$c->[1];my $w=@{$c->[0]}+@{$c->[1]};push @part,$w*(mean(@{$c->[0]})-mean(@{$c->[1]}));$n+=$w;$k++}
 O(raw=>R(minus(map {mean(@{$_//[]})} @all[0,1])),adjusted=>ratio(summed(@part),$n),strata=>I($k))}
sub jointly {my($rows,@names)=@_;O(map {my $k=$_;$names[$k]=>compare(map {my @f=@$_;my $y=pop @f;my($v)=splice @f,$k,1;["@f",1-$v,$y]} @$rows)} 0..$#names)}
sub run {my %rule=@_;Kit::serve(sub{my($id,$x)=@_;($rule{substr $id,2}//die "no rule $id\n")->(ref $x?$x:die "json\n")})}
1;
