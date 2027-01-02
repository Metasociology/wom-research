amount <- function(v) as.numeric(number(v,0))
membership <- function(x) {
 arity_(x,3); path <- amount(x[[1]]); stay <- 1-share(x[[2]]); for(v in list_(x[[3]])) path <- c(path,path[length(path)]*stay+amount(v)); list(path=as.list(path),peak=int(which(path>=max(path)-1e-9)[1]-1))
}
reciprocity <- function(x) {
 arity_(x,2); me <- str_(x[[2]]); e <- rows(x[[1]],3); a <- strs(e,1); b <- strs(e,2); k <- as.character(unlist(lapply(e,function(v) if(is.null(v[[3]])) "" else str_(v[[3]])))); need(!any(a==b)&&all(k%in%c("","receiver","anyone")))
 count <- function(kind) { n <- c(0,0,0); for(i in which(a==me&k==kind)) { later <- a[b==me&seq_along(a)>i]; j <- if(!length(later)) 3 else if(b[i]%in%later) 1 else 2; n[j] <- n[j]+1 }; ints(n) }
 list(specific=count("receiver"),generalized=count("anyone"),unknown=count(""))
}
spillover <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],3); area <- as.character(unlist(lapply(r,function(v) if(is.null(v[[2]])) NA_character_ else str_(v[[2]])))); n <- nums(r,3,whole); own <- amount(x[[2]]); shared <- number(x[[3]]); lost <- shared!=0&&any(is.na(area)&n>0)
 lapply(seq_along(r),function(i) list(r[[i]][[1]],if(!(lost||shared!=0&&is.na(area[i]))) exact(own,n[i],shared,if(shared==0) 0 else sum(n[area%in%area[i]])-n[i])))
}
accumulate <- function(x) {
 arity_(x,5); r <- keyed(x[[1]],3); need(length(r)==2); keep <- share(x[[2]]); rate <- number(x[[3]],0,10); kind <- str_(x[[4]]); need(kind%in%c("proportional","equal")); periods <- count_(x[[5]],50)
 paths <- lapply(r,function(v) { p <- amount(v[[2]]); n <- number(v[[3]],0,10); need(p>0); for(t in seq_len(periods)) p <- c(p,keep*p[t]+rate*n*(if(kind=="equal") 1 else p[t])); p })
 a <- paths[[1]][c(1,periods+1)]; b <- paths[[2]][c(1,periods+1)]; list(paths=lapply(paths,as.list),gap=as.list(a-b),ratio=lapply(1:2,function(i) if(b[i]!=0) a[i]/b[i]))
}
network <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],5); now <- number(x[[2]]); lasts <- amount(x[[3]]); a <- opts(r,2,bit_); b <- opts(r,3,bit_); t <- opts(r,4,number); m <- nums(r,5,amount); need(all(is.na(t)|t<=now)); p <- heads(r)
 # As written, 10.3 less 10 is .3. In floats it is a little more.
 fresh <- vapply(t,function(v) if(is.na(v)) NA else exact(now,1,v,-1,lasts,-1)<=0,NA); s <- if(length(r)) a==1&b==1&fresh else logical()
 list(ready=as.list(sorted(p[s%in%TRUE])),unknown=as.list(sorted(p[is.na(s)])),amounts=as.list(sort(m[s%in%TRUE])))
}
rules <- list(F17.membership=membership,F17.reciprocity=reciprocity,F17.spillover=spillover,F20.accumulate=accumulate,F20.network=network)
rule <- function(id,x) rules[[substring(id,3)]](x)
