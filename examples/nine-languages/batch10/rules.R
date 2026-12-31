change <- function(a,b) if(length(a)) summed(c(rbind(b,-a)))/length(a) else NULL
network <- function(x) {
 r <- rows(arity_(x,1)[[1]],4); role <- strs(r,1); k <- strs(r,2); need(all(k%in%c("tie","club"))); need(!anyDuplicated(data.frame(role,strs(r,3)))); n <- opts(r,4,function(v) number(v,0,366))
 sure <- role[!is.na(n)&n>=ifelse(k=="tie",24,12)]; possible <- role[is.na(n)|n>=ifelse(k=="tie",24,12)]
 list(size=ints(c(length(sure),length(possible))),diversity=ints(c(length(unique(sure)),length(unique(possible)))))
}
added <- function(x) {
 r <- keyed(arity_(x,1)[[1]],7); w <- lapply(2:5,function(i) nums(r,i,whole)); a <- nums(r,6,number); b <- nums(r,7,number); need(all(w[[1]]<=w[[3]]&w[[2]]<=w[[4]]))
 k <- ifelse(w[[2]]>w[[1]],1,ifelse(w[[2]]<w[[1]]|w[[4]]<w[[3]],4,ifelse(w[[4]]>w[[3]],2,3))); m <- lapply(1:3,function(j) change(a[k==j],b[k==j]))
 list(newRole=minus(m[[1]],m[[3]]),sameRoles=minus(m[[2]],m[[3]]),other=int(sum(k==4)))
}
trajectory <- function(x) { arity_(x,2); d <- number(x[[1]],0,8); b <- 509+61*number(x[[2]],0,6); list(turn=b/152,againstNone=d*(b-76*d)/1000,yearly=(61*d-491)/1000) }
# Deviations from the first value, in units of the largest, about their mean. Large values and very small ones keep their digits.
about <- function(d,unit) { u <- d/unit; u-mean_(u) }
most <- function(d) max(0,abs(d))
dot <- function(a,b) summed(a*b)
correlation <- function(x,y) {
 p <- most(x); q <- most(y); if(p==0||q==0) return(NULL)
 u <- about(x,p); v <- about(y,q); dot(u,v)/(sqrt(dot(u,u))*sqrt(dot(v,v)))
}
items <- function(x) {
 r <- rows(arity_(x,1)[[1]],2); a <- nums(r,1,number); b <- nums(r,2,number); same <- all(vapply(seq_along(a),function(i) exact(a[i],1,b[i],1,a[1],-1,b[1],-1)==0,TRUE))
 a <- a-a[1][seq_len(min(1,length(a)))]; b <- b-b[1][seq_len(min(1,length(b)))]; list(included=if(same) NULL else correlation(a,a+b),excluded=correlation(a,b))
}
apart <- function(x) {
 r <- keyed(arity_(x,1)[[1]],8); g <- strs(r,2); v <- lapply(3:8,function(i) nums(r,i,number))
 lapply(sorted(unique(g)),function(k) { m <- lapply(v,function(t) t[g==k]); list(k,change(m[[1]],m[[2]]),change(m[[3]],m[[4]]),change(m[[5]],m[[6]]),mean_(m[[2]]<m[[1]]&m[[4]]<m[[3]])) })
}
slope <- function(x,y,g) {
 i <- split(seq_along(x),match(g,unique(g))); xs <- lapply(i,function(k) x[k]-x[k[1]]); ys <- lapply(i,function(k) y[k]-y[k[1]]); p <- most(unlist(xs)); q <- most(unlist(ys)); if(p==0) return(NULL); if(q==0) return(0)
 u <- lapply(xs,about,p); summed(unlist(Map(function(a,b) dot(a,b/q),u,ys)))/summed(unlist(lapply(u,function(a) dot(a,a))))*(q/p)
}
fixed <- function(x) {
 r <- rows(arity_(x,1)[[1]],3); g <- strs(r,1); a <- nums(r,2,number); b <- nums(r,3,number); if(!length(r)) return(list(within=NULL,pooled=NULL,repeated=int(0)))
 list(within=slope(a,b,g),pooled=slope(a,b,rep(1,length(a))),repeated=int(length(unique(g[duplicated(g)]))))
}
table_ <- list("45-64"=c(42,46,-88,68,4092,396,7054,1000),"65-74"=c(107,60,-37,61,6332,503,6074,882),"75+"=c(37,70,-2,67,8651,480,7774,692))
periods <- function(x) { k <- str_(arity_(x,1)[[1]]); need(k%in%names(table_)); v <- table_[[k]]; p <- function(i) as.list(v[i:(i+1)]/1e4); list(socializing=list(p(1),p(3)),loneliness=list(p(5),p(7)),change=(v[7]-v[5])/1e4) }
rules <- list(C15.network=network,C15.added=added,C15.trajectory=trajectory,C16.items=items,C16.apart=apart,C16.fixed=fixed,C16.periods=periods)
rule <- function(id,x) rules[[substring(id,3)]](x)
