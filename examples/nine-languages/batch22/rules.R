# The checks of 39 studies as functions of their inputs. A request is [operation, parameters].
cnt <- function(v,lo,hi) { count_(v,hi); need(v>=lo); v }
sized <- function(v,lo,hi) { list_(v); need(length(v)>=lo&&length(v)<=hi); v }
reals <- function(v,lo=-1e9,hi=1e9) vapply(list_(v),function(x) as.numeric(number(x,lo,hi)),0)
counts <- function(v,lo,hi) vapply(list_(v),function(x) as.numeric(cnt(x,lo,hi)),0)
wholes <- function(v) vapply(list_(v),function(x) as.numeric(whole(x)),0)
words <- function(v) vapply(list_(v),str_,"")
word <- function(v,ok) { need(str_(v)%in%ok); v }
less <- function(a,b) exact(a,1,b,-1)
plus <- function(x) if(length(x)) exact(c(rbind(x,1))) else 0
risk <- function(x) 1/(1+exp(-x))
pct <- function(a,b) ratio(100*a,b)
each <- function(x) as.list(unname(x))
once <- function(x) sort(unique(x))
# Rows of whole numbers in order, each once.
tidy <- function(m) { m <- unique(m); m[order(m[,1],m[,2]),,drop=FALSE] }
show <- function(m) lapply(seq_len(nrow(m)),function(i) ints(m[i,]))
near <- function(k,n,printed,unit) (2*unit*k+n)%/%(2*n)==printed   # half goes up
matching <- function(n,printed,unit) { k <- 0:n; k[near(k,n,printed,unit)] }
permute <- function(x,n) if(n==0) list(x[0]) else unlist(lapply(seq_along(x),function(i) lapply(permute(x[-i],n-1),function(p) c(x[i],p))),recursive=FALSE)

jobs <- function(v) vapply(list_(v),function(x) if(is.null(x)) NA_real_ else as.numeric(count_(x,20)),0)
people <- function(v,n) { r <- rows(v,2); e <- cbind(nums(r,1,function(x) count_(x,20)),nums(r,2,function(x) count_(x,20)))+1; need(all(e<=n)&&all(e[,1]!=e[,2])&&!anyDuplicated(pmin(e[,1],e[,2])*100+pmax(e[,1],e[,2]))); e }
across <- function(e,a,b) sum(b[e[,1]]==b[e[,2]]&a[e[,1]]!=a[e[,2]])
rates <- function(v) { r <- rows(sized(v,1,20),2); a <- nums(r,1,whole); n <- nums(r,2,function(x) cnt(x,1,1e6)); need(all(a<=n)); list(a=a,n=n) }
foundations <- list(
 F06.profile=function(p) {
  arity_(p,6); cut <- number(p[[1]],-10,10); slope <- number(p[[2]],-3,3); at <- number(p[[3]],0,5); target <- number(p[[4]],.001,.999); h <- number(p[[5]],0,4); n <- cnt(p[[6]],1,6)
  # The odds at the middle solve (1-p)x^2+(1-2p)cosh(h)x-p=0. The root is written without a difference.
  b <- (1-2*target)*cosh(h); root <- sqrt(b^2+4*(1-target)*target); x <- log(if(b>0) 2*target/(root+b) else (root-b)/(2*(1-target))); m <- x+slope*(seq_len(n)-1-at)
  list(center=x-slope*at-cut,rates=each(50*(risk(m-h)+risk(m+h))),middle=100*risk(x-slope*at))
 },
 F06.steps=function(p) { t <- counts(arity_(p,1)[[1]],0,1e6); need(length(t)>0); each(diff(t)/10) },
 F02.recover=function(p) {
  arity_(p,2); n <- cnt(p[[1]],1,1000); t <- counts(sized(p[[2]],1,6),0,1000); k <- 0:n; pick <- function(ok) lapply(t,function(s) k[ok(abs(2000*k-2*s*n),n)]); fits <- pick(`<`)
  list(fits=lapply(fits,ints),boundary=lapply(pick(`==`),ints),total=if(all(lengths(fits)==1)) int(sum(unlist(fits))))
 },
 F02.splits=function(p) {
  arity_(p,2); f <- counts(arity_(p[[1]],3),0,40); l <- count_(p[[2]],120); need(f[3]>0&&f[1]+f[2]>0); r <- expand.grid(b=0:f[2],a=0:f[1]); r <- cbind(r$a,r$b,l-r$a-r$b); r <- r[r[,3]>=0&r[,3]<=f[3],,drop=FALSE]; g <- once(r[,3])
  list(count=int(nrow(r)),total=int(sum(f)),splits=show(r),gaps=each(g/f[3]-(l-g)/(f[1]+f[2])))
 },
 F08.bounds=function(p) {
  arity_(p,4); c1 <- number(p[[2]],0,1000); h <- number(p[[3]],0,10); s <- number(p[[4]],0,1); need(c1>h)
  b <- lapply(rows(sized(p[[1]],1,6),2),function(r) { n <- cnt(r[[1]],2,1e6); y <- number(r[[2]],0,100); need(y>s); c(log(less(c1,h)/plus(c(y,s))),log(plus(c(c1,h))/less(y,s)))/log(n) })
  list(bounds=lapply(b,each),low=max(vapply(b,`[`,0,1)),high=min(vapply(b,`[`,0,2)))
 },
 F08.curve=function(p) { arity_(p,3); c1 <- number(p[[1]],.01,1000); b <- number(p[[2]],.2,3); list(at=each(c1*counts(sized(p[[3]],1,6),1,1e6)^-b),cutoff=c1^(1/b)) },
 F08.deviations=function(p) { arity_(p,3); c1 <- number(p[[1]],.01,1000); b <- reals(sized(p[[2]],1,4),.2,3); lapply(rows(sized(p[[3]],1,6),2),function(r) { n <- cnt(r[[1]],1,1e6); each(abs(c1*n^-b-number(r[[2]],0,1000))) }) },
 F20.reports=function(p) {
  arity_(p,2); known <- vapply(arity_(p[[1]],4),function(v) if(is.null(v)) NA else flag_(v),NA); nested <- flag_(p[[2]]); r <- unname(as.matrix(expand.grid(rep(list(c(FALSE,TRUE)),4))))[,4:1]
  r <- r[apply(r,1,function(x) all(is.na(known)|known==x)&&(!nested||x[1]>=x[2]&&x[3]>=x[4])),,drop=FALSE]; a <- r[,1]; b <- r[,2]; c1 <- r[,3]; d <- r[,4]; o <- cbind(a&b&c1&d,a&c1|b&d,(a|b)&(c1|d))
  lines <- function(m) lapply(seq_len(nrow(m)),function(i) each(m[i,])); u <- unique(o); list(rows=lines(r),outcomes=lines(o),counts=ints(colSums(o)),differ=lines(r[o[,2]!=o[,3],,drop=FALSE]),distinct=lines(u[order(u[,1],u[,2],u[,3]),,drop=FALSE]))
 },
 F20.openings=function(p) int(length(unique(words(arity_(p,1)[[1]])))),
 F17.contacts=function(p) { arity_(p,3); a <- jobs(p[[2]]); b <- jobs(p[[3]]); need(length(a)==length(b)&&!anyNA(a)&&!anyNA(b)); int(across(people(p[[1]],length(a)),a,b)) },
 F17.assignments=function(p) {
  arity_(p,4); k <- cnt(p[[1]],1,5); a <- jobs(sized(p[[3]],0,12)); b <- jobs(p[[4]]); need(length(a)==length(b)&&!anyNA(b)); e <- people(p[[2]],length(a)); blank <- which(is.na(a)); m <- length(blank); need(m<=4)
  n <- vapply(seq_len(k^m)-1,function(i) { a[blank] <- i%/%k^rev(seq_len(m)-1)%%k; across(e,a,b) },0L); list(counts=ints(n),distinct=ints(once(n)))
 },
 F10.rates=function(p) { arity_(p,2); r <- rates(p[[1]]); w <- rates(p[[2]]); need(length(r$a)==length(w$a)); s <- summed(r$a*w$n/r$n)/sum(w$n); list(overall=sum(r$a)/sum(r$n),standardized=s,change=s-sum(w$a)/sum(w$n),each=each(r$a/r$n)) },
 F11.joint=function(p) { r <- rows(arity_(p,1)[[1]],2); level <- function(i) vapply(r,function(t) if(is.null(t[[i]])) -1 else match(word(t[[i]],c("no","yes*","yes")),c("no","yes*","yes"))-1,0); low <- pmin(level(1),level(2)); list(both=int(sum(low>=0)),strict=int(sum(low==2)),inclusive=int(sum(low>=1))) },
 F11.block=function(p) {
  arity_(p,4); n <- count_(p[[1]],30); l <- counts(arity_(p[[2]],3),0,8); r <- counts(arity_(p[[3]],3),0,8); k <- count_(p[[4]],8); need(k<=sum(l)&&k<=sum(r)&&sum(l)+sum(r)-k<=n)
  # The four cells without a "no". The other reported pairs need a "no" on at least one side.
  g <- expand.grid(a=0:l[1],b=0:l[1],c=0:l[2],d=0:l[2]); g <- g[g$a+g$b<=l[1]&g$c+g$d<=l[2]&g$a+g$c<=r[1]&g$b+g$d<=r[2],]; q <- g$a+g$b+g$c+g$d; right <- pmin(l[1]+l[2]-q,r[3]); below <- pmin(r[1]+r[2]-q,l[3])
  ok <- q<=k&k<=q+right+below+pmin(r[3]-right,l[3]-below); show(tidy(cbind(g$a,q)[ok,,drop=FALSE]))
 },
 F11.totals=function(p) {
  t <- matrix(0,1,2); for(b in sized(arity_(p,1)[[1]],0,6)) { r <- rows(sized(b,1,12),2); x <- cbind(nums(r,1,function(v) count_(v,20)),nums(r,2,function(v) count_(v,20))); t <- tidy(cbind(c(outer(t[,1],x[,1],`+`)),c(outer(t[,2],x[,2],`+`)))) }
  list(totals=show(t),strict=ints(once(t[,1])),inclusive=ints(once(t[,2])))
 }
)

applications <- list(
 F15.open=function(p) {
  arity_(p,2); x <- unique(words(p[[1]])); d <- rows(p[[2]],2); a <- match(strs(d,1),x); b <- match(strs(d,2),x); n <- length(x); m <- matrix(FALSE,n,n); ok <- !is.na(a)&!is.na(b); m[cbind(a,b)[ok,,drop=FALSE]] <- TRUE; int(sum(!(m|t(m))&lower.tri(m)))
 },
 F15.followups=function(p) {
  arity_(p,3); a <- keyed(sized(p[[1]],0,5),2); topic <- heads(a); at <- nums(a,2,whole); s <- rows(sized(p[[2]],0,5),2); when <- nums(s,1,whole); who <- strs(s,2); d <- rows(p[[3]],3); day <- nums(d,1,whole); met <- strs(d,2); about <- strs(d,3); need(!anyDuplicated(who)&&length(s)<=length(a))
  n <- vapply(permute(seq_along(a),length(s)),function(m) if(all(at[m]<when)) sum(vapply(seq_along(s),function(i) any(day>when[i]&met==who[i]&about==topic[m[i]]),NA)) else -1,0); ints(sort(n[n>=0]))
 },
 C01.ratio=function(p) { x <- reals(arity_(p,3),0,1e6); h <- x[3]; need(min(x[1:2])>h); list(ratio=x[1]/x[2],range=list(less(x[1],h)/plus(c(x[2],h)),plus(c(x[1],h))/less(x[2],h))) },
 C02.scores=function(p) {
  arity_(p,4); r <- rows(sized(p[[1]],1,20),2); a <- strs(r,1); b <- strs(r,2); alpha <- share(p[[2]]); if(!flag_(p[[3]])) { new <- !duplicated(cbind(match(a,a),match(b,b))); a <- a[new]; b <- b[new] }; ask <- words(sized(p[[4]],1,8))
  who <- unique(c(a,b)); i <- match(a,who); j <- match(b,who); v <- rep(NA_real_,length(who))
  # One for the person and alpha for each step further down. A circle has no end.
  walk <- function(k,above) { need(!k%in%above); if(is.na(v[k])) v[k] <<- 1+alpha*summed(vapply(j[i==k],walk,0,c(above,k))); v[k] }
  for(k in seq_along(who)) walk(k,integer()); at <- match(ask,who); need(!anyNA(at)); each(v[at])
 },
 C02.odds=function(p) { arity_(p,2); s <- plus(reals(sized(p[[1]],0,10),-20,20)); b <- share(p[[2]]); need(b>0&&b<1); list(log_odds_change=s,odds_ratio=exp(s),new_pct=100*risk(log(b/(1-b))+s)) },
 C04.retention=function(p) { arity_(p,3); a <- whole(p[[1]]); n <- cnt(p[[2]],1,1e6); need(a<=n); list(calculated_pct=100*a/n,hazard_ratio=exp(number(p[[3]],-20,20))) },
 # One cell per number of people never seen and seen once. A whole wave moves the table.
 C04.histories=function(p) {
  arity_(p,2); n <- count_(p[[1]],40); seen <- counts(sized(p[[2]],1,7),0,40); never <- row(diag(n+1))-1; one <- col(diag(n+1))-1; now <- never==n&one==0; out <- matrix(0,0,2)
  for(w in seq_along(seen)) { k <- seen[w]; new <- now&FALSE
   for(fresh in 0:min(k,n)) for(second in 0:min(k-fresh,n)) { s <- which(now&never>=fresh&one>=second&n-never-one>=k-fresh-second); if(length(s)) { a <- never[s]; b <- one[s]; new[cbind(a-fresh,b+fresh-second)+1] <- TRUE; if(w==length(seen)) { z <- a==fresh; out <- rbind(out,cbind((n-a-b+second)[z],rep(fresh,sum(z)))) } } }
   now <- new }
  show(tidy(out))
 },
 C05.top=function(p) {
  arity_(p,5); who <- names_(sized(p[[1]],1,12)); other <- names_(p[[3]]); need(length(who)==length(other)&&all(who%in%other)); g <- graph(who,rows(p[[2]],2),TRUE); k <- count_(p[[4]],12); dense <- flag_(p[[5]]); n <- colSums(g)
  t <- vapply(n,function(v) { h <- n[n>v]; v>0&&length(if(dense) unique(h) else h)<k },NA); a <- sorted(who[t]); b <- sorted(other[t]); list(incoming=ints(sort(n[n>0],decreasing=TRUE)),first=each(a),second=each(b),both=each(a[a%in%b]))
 },
 C05.between=function(p) {
  arity_(p,2); who <- names_(sized(p[[1]],0,7)); g <- graph(who,rows(p[[2]],2),TRUE); m <- length(who); if(!m) return(list()); d <- do.call(rbind,lapply(seq_len(m),function(s) steps(g,s))); ways <- diag(m)
  for(k in seq_len(m-1)) for(s in seq_len(m)) for(v in which(d[s,]==k)) ways[s,v] <- sum(ways[s,which(d[s,]==k-1&g[,v])])
  lapply(seq_len(m),function(v) { x <- outer(ways[,v],ways[v,])/ways; ok <- outer(d[,v],d[v,],`+`)==d; ok[is.na(ok)] <- FALSE; ok[v,] <- FALSE; ok[,v] <- FALSE; diag(ok) <- FALSE; summed(x[ok]) })
 },
 C06.inflow=function(p) { arity_(p,3); x <- wholes(p[[1]]); h <- whole(p[[2]]); c1 <- cnt(p[[3]],1,1e6); need(all(x>=c1)); n <- length(x); s <- sum(x); list(origins_at_threshold=int(n),origins_with_arrivals=ints(c(n,n+(if(c1>1) h else 0))),students=ints(c(s,s+h*(c1-1)))) },
 C06.minimum=function(p) { arity_(p,2); n <- cnt(p[[1]],1,20000); s <- counts(sized(p[[2]],1,5),1,1000); ints((n*(s-1))%/%(100*s)+1) },
 C06.scores=function(p) {
  arity_(p,5); f <- rows(p[[1]],3); a <- strs(f,1); b <- strs(f,2); n <- nums(f,3,whole); cut <- whole(p[[2]]); beta <- number(p[[3]],-1,1); ask <- words(sized(p[[4]],0,8)); into <- flag_(p[[5]]); need(all(a!=b)&&!anyDuplicated(cbind(match(a,a),match(b,b)))); if(into) { z <- a; a <- b; b <- z }
  a <- a[n>=cut]; b <- b[n>=cut]; one <- function(v) sum(a==v); lapply(ask,function(v) one(v)+beta*sum(vapply(b[a==v],one,0L)))
 },
 C06.qualify=function(p) { arity_(p,2); int(sum(wholes(p[[1]])>=whole(p[[2]]))) },
 C07.net=function(p) { arity_(p,2); int(count_(p[[1]])-count_(p[[2]])) }
)

health <- list(
 C09.gaps=function(p) { arity_(p,2); x <- lapply(rows(sized(p[[1]],1,20),2),reals); h <- number(p[[2]],0,100); list(differences=lapply(x,function(r) less(r[1],r[2])),minimum_first=exact(x[[1]][1],1,x[[1]][2],-1,h,-2)) },
 C09.partial=function(p) { arity_(p,3); t <- number(p[[1]],-1e6,1e6)/number(p[[2]],1e-3,1e6); t/sqrt(t^2+cnt(p[[3]],3,1e6)-2) },
 C23.sizes=function(p) { arity_(p,2); f <- counts(arity_(p[[1]],2),1,1e6); l <- whole(p[[2]]); list(printed_gap=int(abs(f[1]-f[2])),size_ratios=each(l/f),possible_overlap=ints(c(0,min(l,f)))) },
 C23.rate=function(p) { arity_(p,2); a <- whole(p[[1]]); n <- whole(p[[2]]); need(a<=n); ratio(a,n) },
 C10.contrast=function(p) {
  arity_(p,6); d <- less(number(p[[1]]),number(p[[3]])); s <- number(p[[2]],.001,100); t <- number(p[[4]],.001,100); z <- number(p[[5]],.01,100); r <- reals(sized(p[[6]],0,10),-1,1); q <- less(s,t)
  list(difference=d,absolute_z=lapply(r,function(x) ratio(abs(d),sqrt(q^2+2*less(1,x)*s*t))),critical_rho=(s^2+t^2-(d/z)^2)/(2*s*t))
 },
 C12.reverse=function(p) { x <- reals(sized(arity_(p,1)[[1]],1,20),-1e6,100); need(all(x<100)); r <- vapply(x,function(v) less(100,v),0); list(remaining=each(r),reversed=each(100*x/r)) },
 C16.bounds=function(p) { arity_(p,4); t <- reals(sized(p[[1]],1,10)); r <- number(p[[2]]); a <- number(p[[3]],0,1e6); b <- number(p[[4]],0,1e6); c1 <- plus(t); lo <- abs(less(a,b)); list(change=c1,reference_contrast=plus(c(t,r)),se=list(lo,plus(c(a,b))),cap=ratio(abs(c1),lo)) },
 C16.overlap=function(p) { arity_(p,3); n <- whole(p[[1]]); b <- whole(p[[3]]); a <- count_(p[[2]],3e6)-2*n; need(a>=0&&a<=n&&b<=n); lapply(c(min(a,b),max(0,a+b-n)),function(x) ints(c(x,a-x,b-x))) },
 C15.roles=function(p) { r <- rows(arity_(p,1)[[1]],2); k <- strs(r,1); d <- strs(r,2); need(all(k%in%c("child","association"))&&all(d%in%c("monthly","fortnightly"))); int(length(unique(k[k=="association"|d=="fortnightly"]))) },
 C15.curves=function(p) {
  arity_(p,5); a <- count_(p[[1]],100); step <- count_(p[[2]],10); last <- cnt(p[[3]],1,30); at <- count_(p[[4]],30); need(at<last); d <- 0:last; lapply(counts(sized(p[[5]],0,8),0,50),function(t) { y <- a*d-d^2+step*t*d; list(ints(d[y==max(y)]),int(y[at+2]-y[at+1])) })
 },
 C11.means=function(p) { arity_(p,2); k <- count_(p[[2]],30); r <- lapply(sized(p[[1]],1,20),function(v) counts(sized(v,max(1,k),30),0,100)); list(mean_(vapply(r,function(v) sum(v)/length(v),0)),mean_(unlist(r))) },
 C11.values=function(p) { arity_(p,2); s <- number(p[[2]],-20,20); lapply(reals(sized(p[[1]],0,10),-20,20),function(v) exp(less(s,v))) },
 C11.interval=function(p) { arity_(p,4); v <- number(p[[1]],0,1000); h <- number(p[[2]],0,100); b <- number(p[[3]],-20,20); k <- number(p[[4]],0,10); need(v>h); list(log(less(v,h))-b-k,log(plus(c(v,h)))-b+k) }
)

allowed <- function(i,j,g,within) i!=j&(i%/%g==j%/%g)==within
# Four cells times 2(2q-1), so that nothing is divided before the signs are known.
cells <- function(q,c1,a) {
 both <- c(a,q,a,q,q,q,q,q,a,-1,c1,1,q,-2); off <- both*c(-1,1); twice <- 2*exact(q,2,1,-1)
 o <- 100000*(c(exact(both),exact(rep(q,8),q,-2,off),exact(c1,2,q,2,1,-2,off),exact(rep(c(a,q),4),a,-2,off))/twice); need(all(o>=0)); o
}
relations <- list(
 F12.gaps=function(p) {
  arity_(p,2); r <- rows(p[[1]],3); y <- nums(r,1,function(v) count_(v,1000)); f <- nums(r,2,flag_)==1; h <- vapply(r,function(t) if(is.null(t[[3]])) NA_character_ else word(t[[3]],c("low","high")),""); mixed <- flag_(p[[2]]); on <- !is.na(h)&(mixed|!f)
  list(route=minus(mean_(y[on]),mean_(y[f&is.na(h)])),helper=minus(mean_(y[on&h%in%"high"]),mean_(y[on&h%in%"low"])))
 },
 R05.tables=function(p) {
  arity_(p,6); n <- cnt(p[[1]],2,400); r <- counts(p[2:5],0,100); ask <- count_(p[[6]],400); o <- list()
  for(s in seq_len(n-1)) { a <- matching(s,r[3],100); b <- matching(n-s,r[4],100); if(length(a)&&length(b)) { x <- rep(a,each=length(b)); y <- rep(b,length(a)); t <- x+y; ok <- t>0&near(t,n,r[1],100); ok[ok] <- near(x[ok],t[ok],r[2],100); if(any(ok)) o[[length(o)+1]] <- cbind(s,x[ok],y[ok]) } }
  o <- if(length(o)) do.call(rbind,o) else matrix(0,0,3); s <- o[,1]; list(candidates=show(o),count=int(nrow(o)),low=if(length(s)) int(min(s)),high=if(length(s)) int(max(s)),asked=int(sum(s==ask)))
 },
 R05.sum=function(p) int(sum(wholes(arity_(p,1)[[1]]))),
 R07.status=function(p) { x <- wholes(arity_(p,4)); need(x[1]<x[3]&&x[3]<=x[4]); if(x[4]<=x[2]) "conflict" else if(x[3]>x[2]) "compatible" else "unknown" },
 R07.flows=function(p) { arity_(p,4); e <- rows(p[[1]],4); k <- words(p[[2]]); a <- str_(p[[3]]); b <- str_(p[[4]]); int(sum(strs(e,1)=="transfer"&strs(e,2)%in%k&strs(e,3)==a&strs(e,4)==b)) },
 R08.losses=function(p) {
  arity_(p,3); g <- cnt(p[[1]],2,4); places <- 0:(2*g-1)
  n <- lapply(1:2,function(k) {
   x <- counts(p[[k+1]],0,7); need(length(x)==2*g&&!anyDuplicated(x)&&all(x<2*g)&&all(allowed(places,x,g,k==1))); h <- numeric(2*g+1)
   go <- function(i,free,gone) if(i==2*g) h[gone+1] <<- h[gone+1]+1 else for(j in free[allowed(i,free,g,k==1)]) go(i+1,free[free!=j],gone+(x[i+1]!=j)); go(0,places,0); h })
  m <- outer(n[[2]],n[[1]]); at <- which(m>0); structure(ints(m[at]),names=paste0((at-1)%/%(2*g+1),",",(at-1)%%(2*g+1)))
 },
 R08.counts=function(p) { arity_(p,4); n <- cnt(p[[1]],1,3000); m <- lapply(counts(p[2:4],0,1000),function(v) matching(n,v,1000)); r <- expand.grid(b=m[[2]],a=m[[1]]); r <- cbind(r$a,r$b,n-r$a-r$b); show(r[r[,3]%in%m[[3]],,drop=FALSE]) },
 R13.adjusted=function(p) { arity_(p,2); o <- share(p[[1]]); c1 <- share(p[[2]]); need(c1<1); x <- 100*less(o,c1)/less(1,c1)
  # Six places, and a value in the middle goes up. x*1e6 may miss the middle by a few steps in floats, so the step is settled on the numbers as written.
  reached <- function(k) exact(2e8,o,-2e8,c1,1,1,-1,c1,-2*k,1,2*k,c1)>=0; k <- floor(x*1e6+.5)
  if(abs(k)<2^53) { while(!reached(k)) k <- k-1; while(reached(k+1)) k <- k+1 }      # beyond this a float holds no six places
  list(pct=x,rounded=k/1e6) },
 R13.mass=function(p) {
  arity_(p,4); q <- share(p[[1]]); c1 <- share(p[[2]]); o <- share(p[[3]]); k <- number(p[[4]],-1,1); need(q!=.5); a <- cells(q,c1,o); b <- cells(q,c1,exact(c1,1,k,1,k,-c1)); list(p2=exact(c1,1,q,1,1,-1)/exact(q,2,1,-1),tables=list(each(a),each(b)),shifted=summed(abs(a-b))/2)
 },
 R13.marks=function(p) { r <- vapply(list_(arity_(p,1)[[1]]),function(x) sum(vapply(list_(x),function(v) as.numeric(bit_(v)),0)),0); list(rows=ints(r),total=int(sum(r))) },
 R13.change=function(p) 100*expm1(number(arity_(p,1)[[1]],-20,20)),
 R22.compare=function(p) {
  arity_(p,2); ok <- c("+","-","ns","?"); x <- lapply(p,function(v) { r <- rows(v,2); m <- cbind(strs(r,1),strs(r,2)); need(all(m%in%ok)); matrix(match(m,ok),length(r),2) }); a <- x[[1]]; b <- x[[2]]; need(nrow(a)==nrow(b)); turned <- c(2,1,3,4)
  lapply(0:3,function(m) { u <- if(m>1) a[,2:1,drop=FALSE] else a; if(m%%2) u[] <- turned[u]; s <- b!=4; ints(c(sum(s&u==b),sum(s&u!=4&u!=b),sum(s&u==4))) })
 },
 R03.weights=function(p) {
  arity_(p,4); l <- reals(sized(p[[1]],1,6),0,1); known <- reals(p[[2]],0,1); miss <- count_(p[[3]],3); b <- reals(sized(p[[4]],1,10),0,1); n <- length(known)+miss; need(n>0); fill <- if(miss) unname(as.matrix(expand.grid(rep(list(l),miss)))) else matrix(0,1,0)
  x <- lapply(seq_len(nrow(fill)),function(i) c(known,fill[i,])); m <- vapply(x,function(k) plus(k)/n,0); z <- vapply(x,function(k) sign(exact(rbind(k,length(b)),rbind(b,-n))),0); list(range=list(min(m),max(m)),counts=ints(c(sum(z<0),sum(z==0),sum(z>0))),other=plus(b)/length(b))
 },
 R03.variance=function(p) { x <- counts(sized(arity_(p,1)[[1]],2,50),0,1000); n <- length(x); ss <- n*sum(x^2)-sum(x)^2; v <- c(ss/n^2,ss/(n*(n-1))); list(variances=each(v),sd=each(floor(sqrt(v)*1000+.5)/1000)) }
)

bridges <- list(
 R23.compare=function(p) {
  arity_(p,2); way <- c("higher","lower"); r <- vapply(list_(p[[1]]),function(v) if(is.null(v)) NA_character_ else { arity_(v,2); if(word(v[[1]],way)==word(v[[2]],way)) "higher" else "lower" },""); c1 <- words(p[[2]]); need(all(c1%in%c(way,"unclear"))&&length(r)==length(c1))
  lapply(seq_along(r),function(i) if(!is.na(r[i])) r[i]==c1[i])
 },
 R23.tally=function(p) {
  arity_(p,2); who <- str_(p[[2]]); e <- lapply(list_(p[[1]]),function(v) { r <- rows(v,2); a <- strs(r,1); b <- strs(r,2); need(all(a!=b)&&!anyDuplicated(cbind(match(a,a),match(b,b)))); list(a,b) }); a <- as.character(unlist(lapply(e,`[[`,1))); b <- as.character(unlist(lapply(e,`[[`,2)))
  got <- a[b==who]; sent <- b[a==who]; ints(c(length(got),length(sent),length(unique(got)),length(unique(sent))))
 },
 R24.friend=function(p) { v <- arity_(p,1)[[1]]; if(!is.null(v)) cnt(v,1,6)>3 },
 R24.contrast=function(p) { arity_(p,4); d <- less(number(p[[1]]),number(p[[2]])); a <- number(p[[3]],0,1e6); b <- number(p[[4]],0,1e6); lo <- abs(less(a,b)); hi <- plus(c(a,b)); list(egoMinusAlter=d,se=list(lo,hi),absRatio=list(ratio(abs(d),hi),ratio(abs(d),lo))) },
 R25.turnover=function(p) {
  arity_(p,4); n <- cnt(p[[1]],1,1e6); x <- wholes(p[2:4]); seen <- x[1]; same <- x[2]; other <- x[3]; need(other<=same&&same<=seen&&seen<=n); c1 <- seen-same+other
  list(sameNames=int(same-other),differentSize=int(seen-same),changed=int(c1),sameSizePct=pct(other,same),completePct=pct(c1,seen),missing=int(n-seen),allPctIfMissingBinary=list(pct(c1,n),pct(c1+n-seen,n)))
 },
 R25.lists=function(p) { arity_(p,2); k <- count_(p[[1]],12); m <- count_(p[[2]],12); need(k<=m); i <- 0:k; ints(choose(k,i)*choose(m-k,k-i)) },
 R26.capped=function(p) { arity_(p,2); c1 <- wholes(sized(p[[1]],2,20)); w <- number(p[[2]],0,100); n <- sum(c1); x <- pct(c1[length(c1)],n); list(people=int(n),nominations=int(sum((seq_along(c1)-1)*c1)),unweightedPct=x,weightedMinusUnweightedPp=minus(w,x)) },
 R26.changes=function(p) {
  arity_(p,5); who <- names_(sized(p[[1]],0,7)); all_ <- 0:(2^length(who)-1)
  sets <- lapply(2:3,function(k) { names_(p[[k]]); shown <- sum(vapply(p[[k]],function(s) 2^(at_(who,s)-1),0)); f <- if(is.null(p[[k+2]])) NA else flag_(p[[k+2]]); all_[bitwAnd(all_,shown)==shown&(is.na(f)|f==(all_!=shown))] })
  ones <- vapply(all_,function(m) sum(m%/%2^(0:6)%%2),0); ints(once(ones[outer(sets[[1]],sets[[2]],bitwXor)+1]))
 }
)

comparisons <- list(
 F04.unions=function(p) { arity_(p,2); a <- count_(p[[1]],1000); b <- count_(p[[2]],1000); ints(max(a,b):(a+b)) },
 R28.paths=function(p) { n <- cnt(arity_(p,1)[[1]],1,4); lapply(permute(seq_len(n),n),function(o) lapply(0:n,function(k) ints(seq_len(n)%in%o[seq_len(k)]))) },
 R29.concentration=function(p) { x <- reals(sized(arity_(p,1)[[1]],2,30),0,1e9); if(all(x==0)) return(NULL); mean_(vapply(seq_along(x),function(i) { t <- pmax(x[i],x[-i]); y <- x[-i][t>0]; t <- t[t>0]; (mean_(x[i]/t/(x[i]/t+y/t))-.5)^2 },0)) },
 R30.losses=function(p) { x <- reals(sized(arity_(p,1)[[1]],0,50)); list(plus(abs(x)),if(length(x)) exact(rbind(x,x)) else 0) }
)

corrections <- list(
 R31_X03.increment=function(p) { arity_(p,3); a <- share(p[[1]]); b <- share(p[[2]]); need(all(vapply(arity_(p[[3]],4),flag_,NA))&&a<=b); less(b,a) },
 R15.times=function(p) lapply(sized(arity_(p,1)[[1]],0,10),function(t) exp(plus(reals(sized(t,1,10),-20,20)))),
 R15.months=function(p) { arity_(p,4); c1 <- number(p[[1]],-20,20); s <- number(p[[2]],-1,1); age <- number(p[[3]],0,80); r <- rows(sized(p[[4]],1,6),2); t <- nums(r,1,function(v) number(v,-.05,.05))*age^2/nums(r,2,function(v) cnt(v,1,1e6)); list(ageTerm=each(t),months=each(exp(exact(c1,1,s,age)+t))) },
 R32.risk=function(p) { arity_(p,2); r <- number(p[[1]],0,100); b <- share(p[[2]]); need(r>0&&b>0&&exact(r,b,1,-1)<=0); list(100*exact(r,b),100*exact(r,b,1,-b)) },
 R32.range=function(p) lapply(rows(sized(arity_(p,1)[[1]],1,20),3),function(r) { x <- reals(r); need(x[2]<=x[3]); list(less(x[2],x[1]),less(x[3],x[1])) })
)

groups <- list(foundations=foundations,applications=applications,health=health,relations=relations,bridges=bridges,comparisons=comparisons,corrections=corrections)
rule <- function(id,x) { arity_(x,2); f <- groups[[substring(id,9)]][[str_(x[[1]])]]; need(!is.null(f)); f(x[[2]]) }
