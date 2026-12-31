FORETOLD <- list("received closeness"=c(2,.025),"given closeness"=c(2,.075),"received consultation"=c(2,.052),"given consultation"=c(2,.141),
 "own closeness"=c(3,.4),"own consultation"=c(3,.777),"conversations"=c(4,.526),"meetings"=c(4,.966))
# One answer sheet has room for five names.
sheet <- function(who,ties) { g <- graph(who,ties,TRUE); need(all(rowSums(g)<=5)); g }
directions <- function(x) {
 arity_(x,3); who <- names_(x[[1]]); away <- names_(x[[2]]); need(all(away%in%who)); r <- rows(x[[3]],3); sheet(who,r)
 s <- nums(r,3,function(v) count_(v,4)); a <- heads(r); b <- strs(r,2); need(all(s>=1)&&!any(a%in%away))
 lapply(who,function(p) list(p,int(sum(s[b==p])),if(p%in%away) NULL else int(sum(s[a==p])),all(away==p)))
}
foretell <- function(x) {
 m <- str_(arity_(x,1)[[1]]); need(m%in%names(FORETOLD)); t <- FORETOLD[[m]]
 list(table=int(t[1]),p=t[2],significant=t[2]<.05,model=if(t[2]<.05) list(-.103,.046,.902))
}
waves <- function(x) {
 arity_(x,3); who <- names_(x[[1]]); n <- length(who); need(n>0); q <- rows(x[[2]],2); w <- nums(q,1,whole); k <- strs(q,2); need(!anyDuplicated(data.frame(w,k)))
 r <- rows(x[[3]],4); rw <- nums(r,1,whole); rk <- strs(r,2); need(all(vapply(seq_along(r),function(i) any(w==rw[i]&k==rk[i]),NA)))
 lapply(order(match(k,sorted(unique(k))),w),function(i) {
  ties <- lapply(r[rw==w[i]&rk==k[i]],function(t) t[3:4]); g <- sheet(who,ties); got <- colSums(g); m <- length(ties)
  list(k[i],int(w[i]),int(m),m/n,ratio(sum(g&t(g)),m),as.list(sorted(who[m>0&got==max(got)])))
 })
}
alone <- function(x) {
 arity_(x,2); r <- keyed(x[[1]],2); who <- heads(r); had <- opts(r,2,bit_); g <- sheet(who,rows(x[[2]],2)); free <- rowSums(g)+colSums(g)==0
 list(noProblem=as.list(who[free&!is.na(had)&had==0]),withProblem=as.list(who[free&!is.na(had)&had==1]),unknown=as.list(who[free&is.na(had)]))
}
rules <- list(C04.directions=directions,C04.foretell=foretell,C05.waves=waves,C05.alone=alone)
rule <- function(id,x) rules[[substring(id,3)]](x)
