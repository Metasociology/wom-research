M <- 1e6
rows <- function(x,n) { list_(x); for(r in x) arity_(r,n); x }
sample_ <- function(x,n) { rows(x,n); need(length(x)>=1&&length(x)<=1000); x }
names_ <- function(x) { need(every(list_(x),isname)); s <- as.character(unlist(x)); need(!anyDuplicated(s)); s }
ids <- function(x) names_(lapply(x,`[[`,1))
gap <- function(a,b) if(length(a)&&length(b)) mean_(a)-mean_(b) else NULL
nums <- function(x,i,m) vapply(x,function(r) count_(r[[i]],m),0)
moves <- function(x) {
 arity_(x,4); city <- names_(x[[1]]); z <- str_(x[[2]]); wide <- flag_(x[[4]]); need(z%in%city); into <- out <- 0
 for(r in rows(x[[3]],4)) {
  a <- str_(r[[1]]); b <- str_(r[[2]]); head <- flag_(r[[3]]); n <- count_(r[[4]])
  if(!head||a==b||!(wide||all(c(a,b)%in%city))) next
  if(b==z) into <- into+n
  if(a==z) out <- out+n
  need(max(into,out)<=MAXC)
 }
 list(inbound=int(into),outbound=int(out),net=int(into-out))
}
nonmembers <- function(x) {
 arity_(x,3); need(every(x,function(v) iscount(v,M))); n <- x[[1]]; m <- x[[2]]; h <- x[[3]]; need(n>0&&m<=n&&h<=n); rest <- n-m
 list(ratio(max(0,h-m),rest),ratio(min(rest,h),rest))
}
# A pair is kept as an ordered list of two names. Joining names into one string could merge different pairs.
arcs <- function(x,directed) unique(lapply(rows(x,2),function(r) { p <- c(str_(r[[1]]),str_(r[[2]])); need(p[1]!=p[2]); if(directed) p else sort(p,method="radix") }))
closure <- function(x) { arity_(x,2); p <- arcs(x[[1]],FALSE); list(eligible=int(length(p)),closed=if(is.null(x[[2]])) NULL else int(sum(p%in%arcs(x[[2]],FALSE)))) }
support <- function(x) {
 r <- rows(arity_(x,1)[[1]],4); k <- as.numeric(nums(r,1,1)+nums(r,2,1)+(nums(r,3,9)>=3)>=2); h <- nums(r,4,1); j <- sum(k*h)
 list(strong=int(sum(k)),providers=int(sum(h)),joint=int(j),helpGivenStrong=ratio(j,sum(k)),strongGivenHelp=ratio(j,sum(h)))
}
loan <- function(x) { arity_(x,2); got <- bit_(x[[2]])==1; r <- rows(x[[1]],3); ids(r); w <- nums(r,2,1); can <- any(w*nums(r,3,1)==1); list(willing=int(sum(w)),feasible=can,received=got,unlisted=got&&!can) }
resources <- function(x) {
 arity_(x,2); r <- rows(x[[1]],2); k <- ids(r); s <- nums(r,2,100); u <- x[[2]]; if(!is.null(u)) need(str_(u)%in%k)
 list(reachable=if(length(s)) int(max(s)) else NULL,mobilized=if(is.null(u)) NULL else int(s[match(u,k)]))
}
attainment <- function(x) {
 r <- rows(arity_(x,1)[[1]],2); g <- vapply(r,function(t) str_(t[[1]]),""); s <- nums(r,2,100); need(all(g%in%c("formal","low","high")))
 list(between=gap(s[g!="formal"],s[g=="formal"]),within=gap(s[g=="high"],s[g=="low"]))
}
dimensions <- function(x) { r <- rows(arity_(x,1)[[1]],2); a <- nums(r,1,1); b <- nums(r,2,1); list(n=int(length(r)),`local`=int(sum(a)),across=int(sum(b)),joint=int(sum(a*b))) }
change <- function(x) {
 w <- lapply(arity_(x,2),function(v) { rows(v,3); need(length(v)<=5); list(id=ids(v),act=nums(v,2,1),rep=nums(v,3,1)) }); p <- w[[1]]; q <- w[[2]]
 i <- match(p$id,q$id); k <- !is.na(i); moved <- p$act[k]!=q$act[i[k]]; told <- p$rep[k]!=q$rep[i[k]]
 list(reports=list(int(sum(p$rep)),int(sum(q$rep))),exits=int(sum(!k)),entries=int(length(q$id)-sum(k)),behavior=int(sum(moved)),reportsOnly=int(sum(!moved&told)))
}
exchange <- function(x) {
 a <- list_(arity_(x,1)[[1]]); need(every(a,isname)); e <- as.character(unlist(a)); n <- length(e)
 need(all(e%in%c("A>B","B>A","close","time","promise","withdraw","end"))&&!("end"%in%head(e,-1))&&all(cumsum((e=="promise")-(e=="withdraw"))>=0))
 list(phases=a,reciprocal=all(c("A>B","B>A")%in%e),intensive=all(c("close","time")%in%e),endpoint=if("end"%in%e) "observed" else "censored")
}
perception <- function(x) {
 arity_(x,3); ego <- str_(x[[1]]); r <- arcs(x[[2]],TRUE); s <- arcs(x[[3]],TRUE); at <- function(i) sum(vapply(r,function(p) p[i]==ego,NA))
 list(outgoing=int(at(1)),incoming=int(at(2)),added=int(sum(!s%in%r)),omitted=int(sum(!r%in%s)))
}
composition <- function(x) { arity_(x,2); ego <- str_(x[[1]]); need(every(list_(x[[2]]),isname)); a <- as.character(unlist(x[[2]])); n <- length(a); need(n<=5); list(egoDifference=ratio(sum(a!=ego),n),pairDifference=ratio(sum(outer(a,a,"!=")),n*(n-1))) }
opportunities <- function(x) { s <- lapply(arity_(x,4),names_); need(all(unlist(s)%in%s[[1]])); z <- setdiff(intersect(s[[1]],s[[3]]),s[[2]]); n <- length(s[[1]]); list(openBefore=int(n-length(s[[2]])),openAfter=int(n-length(s[[3]])),closed=int(length(z)),introducedAndClosed=int(sum(z%in%s[[4]]))) }
quadratic <- function(x) {
 arity_(x,5); b <- real_(x[[1]]); q <- real_(x[[2]]); lo <- real_(x[[3]]); hi <- real_(x[[4]]); lag <- count_(x[[5]]); need(0<=lo&&lo<hi&&q<=0); if(lag!=1) return(NULL)
 l <- b+2*q*lo; r <- b+2*q*hi; if(l>0) { if(r<0) "interior peak" else "increasing" } else if(r<0) "decreasing" else "flat"
}
billing <- function(x) {
 arity_(x,6); z <- str_(x[[1]]); now <- names_(x[[3]]); p <- count_(x[[4]]); w <- count_(x[[5]]); d <- flag_(x[[6]]); at <- match(z,now); need(!is.na(at)&&p<length(now)); n <- 0
 for(r in rows(x[[2]],2)) { y <- count_(r[[1]]); cast <- names_(r[[2]]); i <- match(z,cast); if(y>=1&&y<=5&&!is.na(i)) n <- n+length(cast)-i }
 list(incoming=int(n),eligible=at<=10,teamLogOdds=if(at<=10) (163*p+359*w+1224*d)/1000 else NULL)
}
retention <- function(x) {
 arity_(x,2); r <- rows(x[[1]],2); ids(r); need(every(r,function(t) is.null(t[[2]])||iscount(t[[2]],4)&&t[[2]]>=1)); need(every(list_(x[[2]]),isflag)); t <- as.logical(unlist(x[[2]]))
 s <- if(any(vapply(r,function(t) is.null(t[[2]]),NA))) NULL else sum(col_(r,2)); stop <- match(FALSE,t); list(n=int(length(r)),score=int(s),relativeHazard=if(is.null(s)) NULL else exp(-0.103*s),time=int(if(is.na(stop)) length(t) else stop),event=!is.na(stop))
}
top <- function(x,k) {
 n <- length(x); deg <- numeric(n)
 for(i in seq_len(n)) { need(length(list_(x[[i]]))<=5); j <- vapply(x[[i]],function(v) count_(v,n-1),0); need(!anyDuplicated(j)&&!((i-1)%in%j)); deg[j+1] <- deg[j+1]+1 }
 Filter(function(j) deg[j+1]>0&&length(unique(deg[deg>deg[j+1]]))<k,seq_len(n)-1)
}
nominations <- function(x) { arity_(x,3); k <- count_(x[[3]]); need(k>0&&length(list_(x[[1]]))==length(list_(x[[2]]))); p <- top(x[[1]],k); q <- top(x[[2]],k); list(study=ints(p),friendship=ints(q),overlap=ints(intersect(p,q))) }
destinations <- function(x) {
 arity_(x,2); cut <- count_(x[[2]]); need(cut>0); n <- length(list_(x[[1]])); if(n==0) return(list()); rows(x[[1]],n); m <- matrix(vapply(unlist(x[[1]],recursive=FALSE),count_,0),n,byrow=TRUE); need(all(diag(m)==0)); tot <- colSums(m); need(all(tot<=MAXC))
 e <- m>=cut; two <- e%*%e; diag(two) <- 0; lapply(seq_len(n),function(j) list(students=int(tot[j]),origins=int(sum(e[,j])),paths=int(sum(two[,j]))))
}
efficacy <- function(x) { arity_(x,3); n <- count_(x[[2]],M); k <- count_(x[[3]],M); need(k<=n); r <- sample_(x[[1]],2); list(mean_(nums(r,1,1)),mean_(nums(r,2,1)),ratio(k,n)) }
groups <- function(x) {
 arity_(x,3); cut <- count_(x[[2]],M); d <- vapply(arity_(x[[3]],2),real_,0); need(all(abs(d)<=10)); r <- sample_(x[[1]],3); n <- nums(r,1,M); g <- vapply(r,function(t) str_(t[[2]]),""); w <- nums(r,3,M); need(all(w>0)&&all(grepl("^[SD]{3}$",g)))
 k <- ifelse(n>=cut&g=="SSS",1,ifelse(n>=cut&g=="DDD",2,3)); list(lapply(1:3,function(i) sum(w[k==i])/sum(w)),list(-0.151*d[1],-0.053*d[2]))
}
cessation <- function(x) {
 arity_(x,4); g <- str_(x[[1]]); env <- vapply(arity_(x[[2]],2),count_,0,m=M); k <- count_(x[[3]],M); n <- count_(x[[4]],M); need(g%in%c("shared","influence")&&sum(env)>0&&n>0&&k<=n); obs <- numeric(4); f <- numeric(2)
 for(u in 0:1) for(e in 0:1) { w <- env[u+1]*(if(e) k else n-k); i <- 2*u+xor(u,e)+1; obs[i] <- obs[i]+w; for(a in 0:1) f[a+1] <- f[a+1]+w*xor(if(g=="shared") u else a,e) }
 list(ints(obs),as.list(f/sum(obs)))
}
ageing <- function(x) {
 arity_(x,2); cut <- count_(x[[2]],M); need(cut>=45); v <- vapply(sample_(x[[1]],8),function(r) vapply(r,count_,0,m=M),numeric(8)); need(all(v[1,]>=45&v[1,]<=v[2,])&&all(v[7:8,]>=1&v[7:8,]<=4)); old <- v[1,]>=cut; d <- v[4,]-v[3,]
 list(gap(v[4,v[2,]>=cut],v[3,old]),mean_(d[old]),mean_(d[old&v[6,]<v[5,]]),mean_(d[old&v[8,]>v[7,]]))
}
roles <- function(x) {
 arity_(x,3); o <- count_(x[[2]],9); wave <- bit_(x[[3]]); r <- sample_(x[[1]],2); g <- vapply(r,function(t) str_(t[[1]]),""); f <- nums(r,2,2); need(all(g%in%c("child","club"))); d <- o+length(unique(g[f>=1+(g=="child")]))
 list(int(d),if(d<11) int(6+2*wave-2*d) else NULL)
}
community <- function(x) {
 trust <- y <- s <- numeric()
 for(r in sample_(arity_(x,1)[[1]],3)) { a <- Filter(Negate(is.null),arity_(r[[1]],5)); need(every(a,function(v) iscount(v,4)&&v>=1)); i <- bit_(r[[2]]); j <- bit_(r[[3]]); if(length(a)>=3) { trust <- c(trust,mean_(unlist(a))); s <- c(s,i); y <- c(y,j) } }
 list(mean_(trust),mean_(y),if(length(unique(s))==2) (mean_(y[s==0])+mean_(y[s==1]))/2 else NULL)
}
RULE <- list(C07=moves,C09=nonmembers,F06=closure,R05=support,F10=loan,F11=resources,F12=attainment,F17=dimensions,R13=change,R07=exchange,R22=perception,R03=composition,F15=opportunities,C01=quadratic,C02=billing,
 C04=retention,C05=nominations,C06=destinations,C23=efficacy,C10=groups,C12=cessation,C16=ageing,C15=roles,C11=community)
rule <- function(id,x) RULE[[substring(id,3)]](x)
