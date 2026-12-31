available <- function(x) {
 arity_(x,3); r <- keyed(x[[1]],2); who <- heads(r); size <- nums(r,2,whole); own <- at_(who,x[[2]]); all_ <- sum(size); need(size[own]>=1&&all_>1); met <- as.integer(unlist(lapply(list_(x[[3]]),function(v) at_(who,v))))
 need(all(tabulate(met,length(who))<=size-(seq_along(who)==own))); seen <- mean_(as.numeric(met!=own)); expected <- (all_-size[own])/(all_-1); list(observed=seen,expected=expected,excess=minus(seen,expected))
}
close_ <- c(friends=1,family=.75,acquaintances=.5,strangers=0,dislike=0)
density_ <- function(x) {
 p <- as.numeric(unlist(lapply(list_(arity_(x,1)[[1]]),function(v) if(is.null(v)) NA else { need(str_(v)%in%names(close_)); close_[[v]] }))); known <- p[!is.na(p)]; list(density=mean_(known),missing=int(sum(is.na(p))),ifZero=if(length(p)) summed(known)/length(p))
}
# Counted from the first value. Differences stay the same and large values that lie close together keep their digits.
order_ <- function(x) {
 r <- keyed(arity_(x,1)[[1]],4); t <- nums(r,2,bit_); f <- nums(r,3,bit_); y <- nums(r,4,function(v) as.numeric(number(v))); if(length(y)) y <- y-y[1]; gap <- function(k) minus(mean_(y[t==1&f==k]),mean_(y[t==0&f==k]))
 list(before=gap(1),after=gap(0),interaction=minus(gap(0),gap(1)))
}
# Table 2, printed page 370. Opportunity, preference, ability, and coefficients printed without an asterisk.
table_ <- list(known=list(c(black=-1,hispanic=-1),c(extroversion=1),NULL,NULL),discuss=list(c(black=-1,female=-1,hispanic=-1),c(extroversion=1),NULL,NULL),density=list(c(asian=-1),c(extroversion=1),c(quality=1),c(openness=-1)),
 sex=list(c("age squared"=1,female=-1),NULL,NULL,NULL),race=list(c(asian=1,black=1,hispanic=1,native=-1,other=1),c(openness=1),c(accuracy=1),NULL),age=list(c(asian=-1),c(extroversion=-1),NULL,NULL))
related <- function(x) { o <- str_(arity_(x,1)[[1]]); need(o%in%names(table_)); g <- lapply(table_[[o]],function(l) lapply(seq_along(l),function(i) list(names(l)[i],int(l[[i]])))); names(g) <- c("opportunity","preference","ability","unmarked"); g }
joint <- function(x,f,names) { r <- keyed(arity_(x,1)[[1]],5); y <- nums(r,5,function(v) as.numeric(f(v))); if(length(y)) y <- y-y[1]; jointly(cbind(nums(r,2,bit_),nums(r,3,bit_),nums(r,4,bit_)),y,names) }
supply <- function(x) {
 r <- keyed(arity_(x,1)[[1]],3); k <- heads(r); n <- nums(r,2,whole); p <- nums(r,3,share); need(length(r)>0); s <- n*p; most <- vapply(seq_along(r),function(i) all(vapply(seq_along(r),function(j) exact(n[i],p[i],-n[j],p[j])>=0,TRUE)),TRUE)
 list(supply=lapply(seq_along(r),function(i) list(k[i],s[i])),total=summed(s),likeliest=as.list(sorted(k[p==max(p)])),largest=as.list(sorted(k[most])))
}
rules <- list(R03.available=available,R03.density=density_,R03.order=order_,R03.related=related,R03.together=function(x) joint(x,number,c("opportunity","preference","ability")),R05.explain=function(x) joint(x,bit_,c("strength","parentChild","woman")),R05.supply=supply)
rule <- function(id,x) rules[[substring(id,3)]](x)
