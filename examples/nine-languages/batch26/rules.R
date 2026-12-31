# Nineteen claims about citations and journals. A request is [operation, parameters]. All parameters are whole numbers.
code <- function(x,lo=0,hi=1e6) { number(x,lo,hi); need(x==floor(x)); x }
sized <- function(v,a,b) { list_(v); need(length(v)>=a&&length(v)<=b); v }
whole_ <- function(v,a,b,lo=0,hi=1e6) vapply(sized(v,a,b),code,0,lo,hi)
# A matrix with one row per element.
table_ <- function(v,a,b,n,lo=0,hi=1e6) matrix(as.numeric(unlist(lapply(sized(v,a,b),whole_,n,n,lo,hi))),ncol=n,byrow=TRUE)
tx <- function(x) sprintf("%.0f",x+0)
over <- function(a,b) paste0(tx(a),"/",tx(b))
gcd <- function(a,b) { while(b>0) { r <- a%%b; a <- b; b <- r }; a }
frac <- function(a,b) { g <- gcd(abs(a),b); if(g==b) tx(a/g) else over(a/g,b/g) }
fracs <- function(a,b) lapply(a,frac,b)
up <- function(a,b) -((-a)%/%b)
weighted <- function(x) sum(seq_along(x)*x)
# a/b prints as p thousandths. Both half units are allowed.
rounded <- function(a,b,p) abs(2000*a-2*p*b)<=b
# a/b as the square of a number that prints as p thousandths. The bounds are h*h*b/4 against 1000000*a, in whole parts, so that all numbers stay below 2**53.
root <- function(a,b,p) { q <- function(h) h*h*(b%/%4); r <- function(h) h*h*(b%%4); lo <- max(0,2*p-1); hi <- 2*p+1; q(lo)+up(r(lo),4)<=1e6*a&1e6*a<=q(hi)+r(hi)%/%4 }

SHARE <- factorial(8)/factorial(2:8)
cells <- function(n,m,s,d) { i <- max(0,up((2*m-1)*n,2000)):min(n,((2*m+1)*n)%/%2000); i[root(i*(n-i),n*(n-d),s)] }
cells_ <- function(n,m,s,d) { code(n,1,30000); bit_(d); need(n>d); code(m,0,1000); code(s,0,1000); ints(cells(n,m,s,d)) }
ordered_ <- function(x) { x <- whole_(x,1,7); need(sum(x)>0); frac(sum(x*SHARE[seq_along(x)]),40320*sum(x)) }
tables <- function(n,m,s,mean,sd) {
 code(n,2,30000); m <- whole_(m,2,7,0,1000); s <- whole_(s,2,7,0,1000); need(length(m)==length(s)); code(mean,0,7000); code(sd,0,3000); j <- seq_along(m)
 all_ <- lapply(0:1,function(d) lapply(j,function(i) cells(n,m[i],s[i],d))); for(c1 in all_) need(prod(lengths(c1[-1]))<=50000)
 q <- lapply(0:1,function(d) { x <- unname(as.matrix(expand.grid(all_[[d+1]][-1]))); x <- cbind(n-rowSums(x),x); x <- x[x[,1]%in%all_[[d+1]][[1]],,drop=FALSE]
  a <- colSums(t(x)*j); b <- colSums(t(x)*j^2); x <- x[rounded(a,n,mean)&root(b*n-a^2,n*(n-d),sd),,drop=FALSE]; colSums(t(x)*SHARE[j]) })
 z <- unlist(q); list(ints(lengths(q)),if(length(z)) frac(min(z),40320*n),if(length(z)) frac(max(z),40320*n))
}

parts <- function(p,a,c,r) { p <- whole_(p,1,8,1,1000); a <- whole_(a,1,8,-1000,1000); c <- whole_(c,1,8,-1000,1000); need(length(p)==length(a)&&length(p)==length(c)&&2*abs(sum(p)-1000)<=length(p)); list(p=p,a=a,c=c,r=code(r,-1000,1000)) }
residual <- function(p,a,c,r) { z <- parts(p,a,c,r); w <- function(x,y) sum((1000-z$p)*x*y); va <- 1e9-w(z$a,z$a); vc <- 1e9-w(z$c,z$c); need(va>0&&vc>0); (z$r*1e6-w(z$a,z$c))/sqrt(va*vc) }
# Every printed number may be off by half a unit. Bounds in units of 1/8,000,000,000.
interval <- function(p,a,c,r) {
 z <- parts(p,a,c,r); s <- c(-1,1); w <- function(x,y) rowSums(matrix(vapply(seq_along(x),function(i) range(outer(outer(2000-2*z$p[i]+s,2*x[i]+s),2*y[i]+s)),numeric(2)),2))
 x <- w(z$a,z$c); rest <- (2*z$r+s)*4e6-rev(x); va <- 8e9-rev(w(z$a,z$a)); vc <- 8e9-rev(w(z$c,z$c)); need(va[1]>0&&vc[1]>0)
 v <- sqrt(va*vc); e <- c(rest[1]/v[if(rest[1]<0) 1 else 2],rest[2]/v[if(rest[2]>0) 1 else 2]); list(cross=ints(x),rest=ints(rest),va=ints(va),vc=ints(vc),ends=as.list(e),outward=ints(c(floor(e[1]*1000),ceiling(e[2]*1000))))
}

rows_ <- function(n,a,c,hi,lo,d) {
 whole(n); whole(a); whole(c); whole(d); hi <- whole_(hi,1,5); lo <- whole_(lo,1,5); need(length(hi)==length(lo))
 fill <- function(people,more,tail) { second <- more-weighted(c(0,tail)); r <- c(people-second-sum(tail),second,tail); need(min(r)>=0); ints(r) }
 list(fill(a,d,hi),fill(n-a,c-n-d,lo))
}
# Columns m, u, v, ss and sa with one row per field, and the sizes.
fields <- function(t) {
 r <- lapply(sized(t,1,8),function(f) { arity_(f,2); a <- whole_(f[[1]],1,7); b <- whole_(f[[2]],1,7); need(length(a)==length(b)); z <- a+b; need(sum(z)>0); list(z,c(sum(z),sum(a),weighted(z),sum(seq_along(z)^2*z),weighted(a))) })
 need(length(unique(lengths(lapply(r,`[[`,1))))==1); f <- do.call(rbind,lapply(r,`[[`,2)); colnames(f) <- c("m","u","v","ss","sa"); need(sum(f[,"m"])<=1e6); list(f=as.data.frame(f),z=Reduce(`+`,lapply(r,`[[`,1)))
}
corr <- function(top,a,b) if(a==0||b==0) NULL else top/sqrt(a*b)
corrs <- function(top,a,b) .mapply(corr,list(top,a,b),NULL)
within_ <- function(t) {
 f <- fields(t)$f; q <- with(f,list(u*(m-u),m*ss-v^2,m*sa-u*v)); s <- vapply(q,function(x) sum(x%/%f$m)+summed(x%%f$m/f$m),0)
 list(within=corrs(q[[3]],q[[1]],q[[2]]),pooled=corr(s[3],s[1],s[2]),scatter=as.list(s))
}
margins <- function(t) {
 z <- fields(t); f <- z$f; g <- colSums(f); n <- g[["m"]]; a <- g[["u"]]; s <- g[["v"]]; va <- a*(n-a); vs <- n*g[["ss"]]-s^2; own <- f$m*(n-f$m); j <- seq_along(own)
 list(n=int(n),sizes=ints(z$z),first=int(a),total=int(s),both=corr(n*g[["sa"]]-a*s,va,vs),fields=lapply(j,function(i) list(f$m[i]/n,corr(n*f$u[i]-a*f$m[i],va,own[i]),corr(n*f$v[i]-s*f$m[i],vs,own[i]))),
  pairs=do.call(c,lapply(j,function(i) lapply(seq_len(i-1),function(k) corr(-f$m[i]*f$m[k],own[i],own[k])))))
}

four <- function(s,ns,i,ni) { v <- c(s=whole(s),ns=code(ns,1),i=whole(i),ni=code(ni,1)); need(s<=ns&&i<=ni); v }
gap <- function(s,ns,i,ni) s*ni-i*ns
# The smallest contrast after exactly k changes of records of the second group, or null.
worst <- function(s,ns,i,ni,k,rule) {
 least <- max(if(rule=="any") 0 else 1,k-(ni-i)); if(least>min(k,i)) return(NULL); if(rule=="kept") return(if(k<ni) gap(s+least,ns+k,i-least,ni-k))
 # x of the q records that move and z of the others are a yes before the change.
 q <- 0:min(k,ni-1); x <- pmin(q,least); z <- least-x; min(gap(s,ns+q,i-x-z+(k-q-z),ni-q))
}
word <- function(x,of) { need(is.character(x)&&length(x)==1&&x%in%of); x }
RULES <- c("any","one","kept")
contrast <- function(s,ns,i,ni) { four(s,ns,i,ni); int(gap(s,ns,i,ni)) }
shares <- function(s,ns,i,ni,n) { four(s,ns,i,ni); code(n,1,2e6); need(n>=ns&&n>=ni); g <- gap(s,ns,i,ni); list(int(g),over(s,ns),over(i,ni),over(s-i,n),100*g/(ns*ni)) }
floor_ <- function(s,ns,i,ni,k,r) { four(s,ns,i,ni); code(k,0,30); word(r,RULES); int(worst(s,ns,i,ni,k,r)) }
turning <- function(s,ns,i,ni,r) { four(s,ns,i,ni); word(r,RULES); for(k in 0:30) { w <- worst(s,ns,i,ni,k,r); if(!is.null(w)&&w<0) return(int(k)) }; NULL }
move <- function(s,ns,i,ni,m) { four(s,ns,i,ni); whole(m); need(m<=ni-i&&m<ni); list(over(s,ns+m),over(i,ni-m),int(gap(s,ns+m,i,ni-m))) }
least_ <- function(s,ns,i,ni) { four(s,ns,i,ni); if(s+i==0) return(NULL); m <- max(0,gap(s,ns,i,ni)%/%(s+i)+1); if(m<=ni-i&&m<ni) int(m) }

without <- function(g) { g <- whole_(g,2,100,-4,4); r <- sum(g)-g; list(mean=frac(sum(g),length(g)),without=fracs(r,length(g)-1),signs=ints(c(sum(r<0),sum(r==0),sum(r>0)))) }
compare_ <- function(g,f) { g <- table_(g,2,50,2,1,5); f <- vapply(arity_(f,nrow(g)),flag_,NA); need(2*sum(f)==length(f)); frac(sum(ifelse(f,1,-1)*(g[,1]-g[,2])),sum(f)) }
splits <- function(g) {
 g <- whole_(g,2,50,-4,4); need(length(g)%%2==0); n <- length(g)/2; s <- (-4*n):(4*n); w <- matrix(0,length(s),n+1); w[s==0,1] <- 1  # by sum and size
 for(v in g) for(k in n:1) { from <- seq_along(s)-v; ok <- from>=1&from<=length(s); w[ok,k+1] <- w[ok,k+1]+w[from[ok],k] }
 at <- which(w[,n+1]>0); list(values=lapply(at,function(i) list(frac(2*s[i]-sum(g),n),int(w[i,n+1]))),all=int(sum(w[,n+1])))
}

half_up <- function(a,b) (2*a+b)%/%(2*b)
units <- function(a,b,c,x) { whole(a); whole(b); whole(c); x <- whole_(x,1,9); r <- weighted(x); need(r>0&&a<=r&&b<=c&&c>0); list(over(a,r),over(b,c),half_up(1000*x[1],sum(x))/10) }
kept <- function(a,b,c) { code(a,1); whole(b); whole(c); need(c<=a); list(over(a+b-c,a+b),over(a-c,a),half_up(10000*(a+b-c),a+b)/100,half_up(10000*(a-c),a)/100) }
fewest <- function(x,left) { x <- whole_(x,1,9,0,1e5); whole(left); need(left<=weighted(x)); papers <- 0; for(i in length(x):1) { take <- min(x[i],up(left,i)); papers <- papers+take; left <- max(0,left-take*i) }; int(papers) }
most <- function(r) { r <- table_(r,1,20,2); int(sum(pmin(r[,1],r[,2]))) }
groups <- function(g) { g <- table_(g,1,60,5,0,1000); t <- g[,1]; d <- g[,2]; n <- g[,3]; r <- g[,4]; need(all(t<=2&d<=3&n>=1&n<=5&r<=n&g[,5]>=1&(d<3|n==2&r==2))&&!anyDuplicated(g[,1:4,drop=FALSE])); g }
some <- function(g) sum(g[g[,4]>0,5])
features <- function(g) { g <- groups(g); v <- numeric(26); for(i in seq_len(nrow(g))) { x <- g[i,]; v[x[3]] <- v[x[3]]+x[5]; for(at in c(6+3*x[1],15+3*x[2])) { k <- at+0:2; v[k] <- v[k]+x[5]*c(1,x[3],x[4]) } }; list(with=int(some(g)),vector=ints(v)) }
seats <- function(both,start,count,e) {
 more <- unlist(lapply(0:19,function(k) start+which(e>k)-1)); one <- c(seq_len(both)-1,start+seq_len(count)-1); need(length(more)<=length(one)); j <- c(seq_along(one),seq_along(more)); c(one,more)[order(j,rep(0:1,c(length(one),length(more))))]
}
roster <- function(both,start,count,e) { code(both,0,1000); code(start,both,1000); code(count,0,1000); e <- whole_(e,0,200,0,20); need(length(e)<=count); ints(seats(both,start,count,e)) }
# The least turn of the seats that gives nobody the same paper twice and no pair in use.
turned <- function(who,what,s) who[(seq_along(who)-1+s)%%length(who)+1]*2000+what
turn <- function(who,what,used) { for(s in seq_along(who)-1) { z <- turned(who,what,s); if(!anyDuplicated(z)&&!any(z%in%used)) return(s) }; NULL }
rotate <- function(who,what,used) { who <- whole_(who,1,400,0,1000); what <- whole_(what,1,400,0,1000); need(length(who)==length(what)); u <- table_(used,0,1000,2,0,1000); int(turn(who,what,u[,1]*2000+u[,2])) }
arrange <- function(g) {
 g <- groups(g); x <- g[rep(seq_len(nrow(g)),g[,5]),,drop=FALSE]; paper <- seq_len(nrow(x))-1; have <- rep(paper,x[,4]); lack <- rep(paper,x[,3]-x[,4]); need(length(have)==176&&length(lack)==182)
 a <- seats(29,29,107,rep(c(8,2,1),c(1,13,6))); b <- seats(29,136,97,rep(c(3,2),c(4,22))); s <- turn(a,have,NULL); if(is.null(s)) return(NULL); t <- turn(b,lack,turned(a,have,s)); if(!is.null(t)) list(with=int(some(g)),shifts=ints(c(s,t)))
}

agree <- function(x) { n <- sum(x); by <- (x[1]+x[2])*(x[1]+x[3])+(x[3]+x[4])*(x[2]+x[4]); if(by!=n^2) frac(n*(x[1]+x[4])-by,n^2-by) }
two <- function(t) c(t(table_(t,2,2,2)))
sample_ <- function(r,all_) { r <- table_(r,1,50,2); code(all_,0,1e8); need(all(r[,2]<=r[,1])); n <- sum(r[,1]); ints(c(n,all_,all_-n,sum(r[,2]))) }
higher <- function(r) { r <- table_(r,1,50,2,-1e6,1e6); as.list(over(unname(colSums(r>0)),nrow(r))) }
filled <- function(t,m) { x <- two(t); code(m,0,20); c(list(agree(x)),lapply(0:m,function(j) agree(x+c(0,0,j,m-j)))) }
grades <- function(r) { r <- table_(r,0,100,2,1,9); n <- nrow(r); by <- sum(tabulate(r[,1],9)*tabulate(r[,2],9)); ratio(n*sum(r[,1]==r[,2])-by,n^2-by) }

# Counts of citations: x the values in order and k the papers.
tally <- function(c1) { sized(c1,1,2000); for(r in c1) { arity_(r,2); code(r[[1]],0,1e9); code(r[[2]],1,1e4) }; x <- vapply(c1,`[[`,0,1); k <- vapply(c1,`[[`,0,2); need(!anyDuplicated(x)&&sum(k)<=1e4); o <- order(x); list(x=x[o],k=k[o]) }
side <- function(x,m) { u <- sort(unique(x)); list(x=u,k=vapply(u,function(v) sum(m[x==v]),0)) }
joined <- function(c1) { sized(c1,1,2000); for(r in c1) { arity_(r,3); code(r[[2]],0,1e9); code(r[[1]],0,r[[2]]); code(r[[3]],1,1e4) }; i <- vapply(c1,`[[`,0,1); j <- vapply(c1,`[[`,0,2); m <- vapply(c1,`[[`,0,3); need(sum(m)<=1e4); list(i=i,j=j,m=m,x=side(i,m),y=side(j,m)) }
scores <- function(c1,way) { t <- tally(c1); word(way,c("mid","min","max","dense")); at <- cumsum(t$k); s <- switch(way,mid=2*at-t$k+1,min=at-t$k+1,max=at,dense=seq_along(at)); v <- sum(t$k)*s-sum(t$k*s); lapply(seq_along(v),function(i) ints(c(t$x[i],v[i]))) }
# Digits of a product to the base 10,000,000, the last ones first.
digits <- function(...) {
 z <- 1; for(v in c(...)) { d <- c(v%%1e7,v%/%1e7%%1e7,v%/%1e14); s <- numeric(length(z)+3); for(i in 1:3) { k <- i-1+seq_along(z); s[k] <- s[k]+z*d[i] }; for(i in seq_len(length(s)-1)) { s[i+1] <- s[i+1]+s[i]%/%1e7; s[i] <- s[i]%%1e7 }; z <- s }
 z
}
side_of <- function(a,b) { d <- rev(a-b); d <- d[d!=0]; if(length(d)) sign(d[1]) else 0 }
# The status is -1 below, 0 inside and 1 above the numbers that print as p thousandths. Ranks are taken twice, from the middle rank.
linked <- function(i,j,m,x,y,p) {
 z <- function(t) 2*cumsum(t$k)-t$k-sum(t$k); u <- z(x); v <- z(y); a <- sum(x$k*u^2); b <- sum(y$k*v^2); if(a==0||b==0) return(NULL); d <- sum(m*u[match(i,x$x)]*v[match(j,y$x)])
 square <- digits(4e6,abs(d),abs(d)); s <- if(d<=0||side_of(square,digits((2*p-1)^2,a,b))<0) -1 else if(side_of(square,digits((2*p+1)^2,a,b))>=0) 1 else 0; list(int(d),int(s),d/sqrt(a*b))
}
part <- function(p) code(p,1,1000)
fixed <- function(c1,p) { z <- joined(c1); part(p); linked(z$i,z$j,z$m,z$x,z$y,p) }
# The final counts from low to high take the first or the last of the past counts that are open to them.
extreme <- function(x,y,high,p) {
 left <- x$k; i <- j <- m <- numeric()
 for(e in seq_along(y$x)) { n <- y$k[e]; while(n>0) { open <- which(left>0&x$x<=y$x[e]); need(length(open)>0); k <- if(high) open[1] else open[length(open)]; take <- min(n,left[k]); i <- c(i,x$x[k]); j <- c(j,y$x[e]); m <- c(m,take); n <- n-take; left[k] <- left[k]-take } }
 linked(i,j,m,x,y,p)
}
extremes <- function(x,y,p) { x <- tally(x); y <- tally(y); part(p); need(sum(x$k)==sum(y$k)); lo <- extreme(x,y,FALSE,p); hi <- extreme(x,y,TRUE,p); if(!is.null(lo)) list(low=lo,high=hi,open=unclass(lo[[2]])<=0&&unclass(hi[[2]])>=0) }
witness <- function(c1,x,y,p) { z <- joined(c1); x <- tally(x); y <- tally(y); part(p); need(identical(z$x,x)&&identical(z$y,y)); linked(z$i,z$j,z$m,x,y,p) }

score <- function(r) whole_(r,4,4,1,1000)
# For many b at once. The macro score is 2000*m*t/x + 2000*(n-m)*v/y in units of n/1000. Whole parts and remainders stay below 2**53.
fits <- function(n,m,t,b,r) {
 if(!(t>0&&t<=m&&m<n)) return(rep(FALSE,length(b))); ok <- b>=0&b<=n-m; x <- m+t+b; y <- 2*n-x; ok <- ok&x>0&y>0; x[!ok] <- 1; y[!ok] <- 1
 a <- 4000*m*t; c1 <- 4000*(n-m)*(n-m-b); w <- a%/%x+c1%/%y; rest <- a%%x*y+c1%%y*x; ok&rounded(t,t+b,r[1])&rounded(t,m,r[2])&rounded(2*t,x,r[3])&(2*r[4]-1)*n<=w+rest%/%(x*y)&w+up(rest,x*y)<=(2*r[4]+1)*n
}
span <- function(a,b) if(a<=b) a:b else numeric()
# Rows of t, the first b, the last b and their number.
found <- function(n,m,r) do.call(rbind,lapply(span(max(1,up((2*r[2]-1)*m,2000)),min(m,((2*r[2]+1)*m)%/%2000)),function(t) { b <- span(max(0,up(2000*t,2*r[1]+1)-t),min(n-m,(2000*t)%/%(2*r[1]-1)-t)); b <- b[fits(n,m,t,b,r)]; if(length(b)) c(t,min(b),max(b),length(b)) }))
people <- function(n,m) { code(n,2,6e5); code(m,1,n-1) }
matches <- function(n,m,t,b,r) { code(n,2,6e5); for(v in list(m,t,b)) code(v,-1e6,1e6); r <- score(r); fits(n,m,t,b,r) }
band <- function(n,m,r) { people(n,m); r <- score(r); z <- found(n,m,r); lapply(seq_len(NROW(z)),function(i) ints(z[i,])) }
points_ <- function(n,m,r) {
 people(n,m); z <- lapply(lapply(sized(r,2,6),score),function(x) found(n,m,x)); if(any(vapply(z,is.null,NA))) return(NULL); h <- z[[length(z)]]; others <- z[-length(z)]; need(all(vapply(others,function(g) h[1,1]>g[nrow(g),1],NA)))
 best <- function(q,which_) q[,which_(q[1,]/q[2,])]; every_ <- function(v,f) vapply(v,f,numeric(2)); rows <- seq_len(nrow(h))
 low <- best(every_(rows,function(i) best(every_(others,function(g) best(rbind(h[i,2]-g[,3],h[i,1]-g[,1]),which.min)),which.max)),which.min)
 high <- best(every_(rows,function(i) best(every_(others,function(g) best(rbind(h[i,3]-g[,2],h[i,1]-g[,1]),which.max)),which.max)),which.max)
 list(frac(low[1],low[2]),frac(high[1],high[2]),ints(vapply(z,function(g) sum(g[,4]),0)))
}
gaps <- function(c1,x) { c1 <- table_(c1,2,10,2); arity_(x,2); u <- code(x[[1]],0,1e4); v <- code(x[[2]],1,1e4); cost <- v*c1[,2]-u*c1[,1]; n <- length(cost); fracs(cost[-n]-cost[n],v) }

# n voters for each of the models with c yes each, of which k are needed.
ballot <- function(n,c1,k) {
 need(n>=1); c1 <- whole_(c1,1,8,0,n); q <- length(c1); code(k,1,q); d <- sort(c1,decreasing=TRUE); s <- k:q; j <- seq_len(k)-1; all_ <- cumsum(d)
 list(c=c1,low=max(0,up(all_[s]-(k-1)*n,s-k+1)),high=min(n,(sum(d)-c(0,all_)[j+1])%/%(k-j)))
}
bounds <- function(n,c1,k) { b <- ballot(code(n,1),c1,k); ints(c(b$low,b$high)) }
realize <- function(n,c1,k,y) {
 b <- ballot(code(n,1),c1,k); whole(y); need(y>=b$low&&y<=b$high); w <- character(); m <- numeric()
 # Every model takes the seats after those of the model before it, in a circle.
 for(turn in 1:2) { size <- if(turn==1) y else n-y; if(size==0) next; v <- if(turn==1) pmin(b$c,y) else pmax(b$c-y,0); from <- c(0,cumsum(v))%%size; cut <- sort(unique(c(from,size))); for(i in seq_len(length(cut)-1)) { w <- c(w,paste(+((cut[i]-from[seq_along(v)])%%size<v),collapse="")); m <- c(m,cut[i+1]-cut[i]) } }
 k <- unique(w); structure(ints(vapply(k,function(x) sum(m[w==x]),0)),names=k)
}
losses <- function(n,m,t,f,k) { code(n,1); code(m,1); a <- ballot(m,t,k); b <- ballot(n-m,f,k); need(length(a$c)==length(b$c)); one <- function(x,y) list(int(x),int(y),frac(m-x+2*y,2)); list(one(a$high,b$low),one(a$low,b$high)) }
models <- function(j) code(j,1,6)
# One row of digits per word of j digits, in order.
words <- function(j) matrix(rep(0:(2^j-1),j)%/%rep(2^(seq_len(j)[j:1]-1),each=2^j)%%2,2^j,j)
votes <- function(j,t) { need(isobj(t)); k <- names(t); v <- numeric(2^j); for(i in seq_along(t)) { need(nchar(k[i])==j&&grepl("\\A[01]+\\z",k[i],perl=TRUE)); v[strtoi(k[i],2)+1] <- whole(.subset2(t,i)) }; v }
by_votes <- function(j,v) vapply(0:j,function(r) sum(v[rowSums(words(j))==r]),0)
sign_of <- function(j) (-1)^(j-rowSums(words(j)))
switch_ <- function(j,p,q,k) { models(j); p <- by_votes(j,votes(j,p)); q <- by_votes(j,votes(j,q)); code(k,1,j); frac(2*q[k]-p[k],2) }
project <- function(j,t,at) {
 models(j); v <- votes(j,t); at <- whole_(at,0,6,0,j-1); need(!anyDuplicated(at)); r <- length(at); if(r==0) return(structure(list(int(sum(v))),names=""))
 to <- words(j)[,at+1,drop=FALSE]%*%2^(r:1-1); structure(ints(vapply(seq_len(2^r)-1,function(i) sum(v[to==i]),0)),names=apply(words(r),1,paste,collapse=""))
}
inspect <- function(j,t) { models(j); v <- votes(j,t); h <- by_votes(j,v); s <- vapply(0:j,function(i) sum(h*choose(0:j,i)),0); e <- sign_of(j); list(hist=ints(h),S=ints(s),u_range=ints(c(s[j+1]-min(v[e>0]),s[j+1]+min(v[e<0])))) }
# Two tables agree on all smaller sets when they differ by the same number with the sign of the parity.
proper <- function(j,a,b) { models(j); d <- votes(j,b)-votes(j,a); u <- d[2^j]; list(all(d==u*sign_of(j)),int(u)) }
decision <- function(j,p,q,k,t,f) { models(j); p <- by_votes(j,votes(j,p)); q <- by_votes(j,votes(j,q)); code(k,1,j); whole(t); whole(f); need(t<=sum(p)&&f<=sum(q)); won <- function(h) sum(h[(k:j)+1]); frac(t-won(p)+2*(won(q)-f),2) }

OPS <- list("FC-Q"=list(cells=cells_,ordered=ordered_,tables=tables),"FC-P"=list(residual=residual,interval=interval),"FC-W"=list(rows=rows_,within=within_,margins=margins),"CR-U"=list(contrast=contrast,shares=shares),"CR-S"=list(floor=floor_,turning=turning),"CR-M"=list(move=move,least=least_),
 "PV-B"=list(without=without),"PV-C"=list(compare=compare_,splits=splits),"EC-U"=list(units=units),"EC-C"=list(kept=kept),"EC-M"=list(fewest=fewest,most=most,features=features,roster=roster,rotate=rotate,arrange=arrange),
 "AM-N"=list(sample=sample_),"AM-R"=list(higher=higher),"AM-K"=list(kappa=function(t) agree(two(t)),filled=filled,grades=grades),"R-F"=list(scores=scores,fixed=fixed),"R-P"=list(extremes=extremes,witness=witness),
 "V-L"=list(matches=matches,band=band,points=points_,gaps=gaps),"V-K"=list(bounds=bounds,realize=realize,losses=losses,switch=switch_),"V-J"=list(project=project,inspect=inspect,proper=proper,decision=decision))
rule <- function(id,x) { arity_(x,2); f <- OPS[[substring(id,3)]][[str_(x[[1]])]]; need(!is.null(f)); do.call(f,unname(arity_(x[[2]],length(formals(f)))),quote=TRUE) }
