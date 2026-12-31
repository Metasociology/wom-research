# Raw JSON reader and typed JSON writer. One request per line: ["id",[arguments]].
# Perl scalars do not separate 10 from "10", so every value keeps a type tag.
package Kit;
use strict;use warnings FATAL=>'all';no warnings 'recursion';
use Exporter 'import';
our @EXPORT=qw(need isnull isnum isstr isbool islist lst len at arity obj has get real count integer bit flag text str I R B S O ratio total serve uniq);
use constant MAX=>9007199254740991;
sub need {die "reject\n" unless $_[0];1}
sub isnull {$_[0]{t} eq 'z'}
sub isnum {$_[0]{t} eq 'n'}
sub isstr {$_[0]{t} eq 's'}
sub isbool {$_[0]{t} eq 'b'}
sub islist {$_[0]{t} eq 'l'}
sub lst {need(islist($_[0]));@{$_[0]{v}}}
sub len {need(islist($_[0]));scalar @{$_[0]{v}}}
sub at {my($v,$i)=@_;need($i>=0&&$i<len($v));$v->{v}[$i]}
sub arity {my($v,$n)=@_;need(len($v)==$n);@{$v->{v}}}
sub obj {need($_[0]{t} eq 'o');$_[0]{v}}
sub has {exists obj($_[0])->{$_[1]}}
sub get {my $m=obj($_[0]);need(exists $m->{$_[1]});$m->{$_[1]}}
sub real {need(isnum($_[0]));$_[0]{v}+0}
sub count {my($v,$max)=@_;my $d=real($v);need($d>=0&&$d<=($max//MAX)&&$d==int($d));$d}
sub integer {my $d=real($_[0]);need(abs($d)<=MAX&&$d==int($d));$d}
sub bit {count($_[0],1)}
sub flag {need(isbool($_[0]));$_[0]{v}}
sub text {need(isstr($_[0]));$_[0]{v}}
sub str {my $s=text($_[0]);need(length $s);$s}
sub uniq {my %h;need(!$h{$_}++) for @_;\%h}
# Output constructors keep integer, real, boolean and string apart.
sub I {defined $_[0]?{o=>'i',v=>$_[0]}:undef}
sub R {defined $_[0]?{o=>'r',v=>$_[0]}:undef}
sub B {{o=>'b',v=>$_[0]?1:0}}
sub S {defined $_[0]?{o=>'s',v=>$_[0]}:undef}
sub O {{o=>'o',v=>[@_]}}
sub ratio {$_[1]?R($_[0]/$_[1]):undef}
sub total {my $s=0;$s+=$_ for @_;$s}
my $src;
sub value {
 $src=~/\G\s+/gc;
 if($src=~/\G\[/gc){my @l;$src=~/\G\s+/gc;return {t=>'l',v=>[]} if $src=~/\G\]/gc;
  while(1){push @l,value();$src=~/\G\s+/gc;next if $src=~/\G,/gc;$src=~/\G\]/gc or die "json\n";return {t=>'l',v=>\@l}}}
 if($src=~/\G\{/gc){my %m;$src=~/\G\s+/gc;return {t=>'o',v=>{}} if $src=~/\G\}/gc;
  while(1){my $k=value();$src=~/\G\s*:/gc or die "json\n";$m{$k->{v}}=value();$src=~/\G\s+/gc;next if $src=~/\G,/gc;$src=~/\G\}/gc or die "json\n";return {t=>'o',v=>\%m}}}
 if($src=~/\G"((?:[^"\\]|\\.)*)"/gc){my $s=$1;my $p=pos $src;
  $s=~s/\\u(d[89ab]..)\\u(d[c-f]..)|\\u(....)|\\(.)/defined $1?chr(0x10000+((hex($1)-0xD800)<<10)+hex($2)-0xDC00):defined $3?chr(hex $3):{n=>"\n",t=>"\t",r=>"\r",b=>"\b",f=>"\f"}->{$4}\/\/$4/gei;
  pos($src)=$p;return {t=>'s',v=>$s}}
 return {t=>'z'} if $src=~/\Gnull/gc;
 return {t=>'b',v=>1} if $src=~/\Gtrue/gc;
 return {t=>'b',v=>0} if $src=~/\Gfalse/gc;
 return {t=>'n',v=>$1,raw=>$1} if $src=~/\G(-?[0-9]+(?:\.[0-9]+)?(?:[eE][-+]?[0-9]+)?)/gc;
 die "json\n";
}
sub quote {my $s=shift;$s=~s/(["\\])/\\$1/g;$s=~s/([\x00-\x1f])/sprintf '\\u%04x',ord $1/ge;'"'.$s.'"'}
sub short {my $d=unpack 'd',pack 'd',shift;for my $n(15..17){my $t=sprintf "%.${n}g",$d;if($t==$d){$t.='.0' unless $t=~/[.e]/;return $t}}die "nonfinite\n"}
sub show {
 my $x=shift;return 'null' unless defined $x;
 return '['.join(',',map {show($_)} @$x).']' if ref $x eq 'ARRAY';
 die "untyped output\n" unless ref $x eq 'HASH';
 if(exists $x->{t}){return 'null' if isnull($x);return $x->{raw} if isnum($x);return show(B($x->{v})) if isbool($x);return quote($x->{v}) if isstr($x);return show($x->{v}) if islist($x);
  return '{'.join(',',map {quote($_).':'.show($x->{v}{$_})} sort keys %{$x->{v}}).'}'}
 my($o,$v)=@$x{qw(o v)};
 return $v==0?'0':sprintf('%.0f',$v) if $o eq 'i';
 return short($v) if $o eq 'r';
 return $v?'true':'false' if $o eq 'b';
 return quote($v) if $o eq 's';
 my @p;for(my $i=0;$i<@$v;$i+=2){push @p,quote($v->[$i]).':'.show($v->[$i+1])}
 return '{'.join(',',@p).'}';
}
sub serve {
 my $f=shift;binmode STDIN;binmode STDOUT;      # decoded here, because the UTF-8 layer stops at U+FFFF, which JSON allows
 while(<STDIN>){
  chomp;$src=$_;utf8::decode($src) or die "input is not UTF-8\n";pos($src)=0;
  my $r=eval{my $q=value();my($id,$x)=arity($q,2);my $y=$f->($id->{v},$x);'{"s":"ok","v":'.show($y).'}'};
  if($@){my $e=$@;chomp $e;$e=~s/ at \S+ line .*//s;$r=$e eq 'reject'?'{"s":"reject"}':'{"s":"error","e":'.quote($e).'}'}
  utf8::encode($r);print $r,"\n";
 }
}
1;
