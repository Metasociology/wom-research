# Three comparison programs as functions of their inputs. A request is [operation, parameters].
TOP <- 2^53-1
ROLES <- c("coordinator","representative","itinerant","gatekeeper","liaison","unknown")
groups <- function(x) vapply(list_(x),function(v) if(is.null(v)) NA_character_ else str_(v),"")
role <- function(a,b,c) ifelse(is.na(a)|is.na(b)|is.na(c),"unknown",ifelse(a==b,ifelse(b==c,"coordinator","representative"),ifelse(a==c,"itinerant",ifelse(b==c,"gatekeeper","liaison"))))
tally <- function(x) {
 g <- groups(x); need(length(g)<=8&&!anyDuplicated(g)); s <- expand.grid(a=g,b=g,c=g,stringsAsFactors=FALSE)
 n <- table(factor(if(length(g)) role(s$a,s$b,s$c) else character(),ROLES)); setNames(lapply(ROLES,function(r) int(n[[r]])),ROLES)
}
pairs_ <- function(x) {
 s <- t(vapply(rows(x,2),function(r) unlist(lapply(r,function(p) lapply(arity_(p,2),str_))),character(4))); near <- s[,1]==s[,3]; apart <- s[,2]!=s[,4]
 part <- function(v) ratio(sum(v),length(x)); list(same_area=part(near),different_job=part(apart),both=part(near&apart))
}
matrix_ <- function(m,who) {
 n <- length(list_(m)); need(n>=1&&n<=30); k <- count_(who,n-1)+1; rows(m,n); g <- matrix(vapply(unlist(m,recursive=FALSE),function(v) as.numeric(bit_(v)),0),n,byrow=TRUE); need(!any(diag(g)==1))
 list(`in`=int(sum(g[,k])),out=int(sum(g[k,])))
}
choices <- function(names,ties,who) { v <- names_(names); g <- graph(v,rows(ties,2),TRUE); k <- at_(v,who); list(`in`=int(sum(g[,k])),out=int(sum(g[k,]))) }
claims <- function(x) {
 place <- strs(rows(x,3),1); claim <- strs(x,2); n <- nums(x,3,function(v) count_(v,TOP)); need(!anyDuplicated(cbind(place,claim)))
 out <- lapply(sorted(unique(claim)),function(c) list(c,int(max(n[claim==c])-min(n[claim==c])))); Filter(function(r) r[[2]]>0,out)
}
# The person whose friends are counted belongs to the group but not to the friends.
scene <- function(m,h,f,g) {
 for(v in list(m,h,f,g)) count_(v,TOP)
 need(g<=h&&g<=f&&f-g<=m-h-1); p <- ratio(g,f); e <- h/m
 list(p=p,e=e,twice_p=if(!is.null(p)) 2*p,bias=if(!is.null(p)&&h>0) 1-p/e)
}
table_ <- function(x) { k <- heads(keyed(x,5)); lapply(match(sorted(k),k),function(i) c(list(scenario=k[i]),do.call(scene,x[[i]][2:5]))) }
# y(u,a) is attendance on the second day for the invitation u and attendance a on the first.
world <- function(y) {
 no <- mean(c(y(0,0),y(1,0))); yes <- mean(c(y(0,1),y(1,1)))
 list(observed_AB=lapply(0:1,function(u) list(int(u),as.numeric(y(u,u)))),B_rate_if_A_0=no,B_rate_if_A_1=yes,difference=yes-no)
}
rates <- function(x) { for(r in rows(arity_(x,2),2)) for(v in r) share(v); world(function(u,a) as.numeric(x[[u+1]][[a+1]])) }
story <- function(x) switch(str_(x),common_cause=world(function(u,a) u),influence=world(function(u,a) a),need(FALSE))

ops <- list(compare=list(role=list(1,function(x) do.call(role,as.list(groups(arity_(x,3))))),tally=list(1,tally),pairs=list(1,pairs_),matrix=list(2,matrix_),choices=list(3,choices),claims=list(1,claims)),
 exposure=list(measures=list(4,scene),table=list(1,table_)),twins=list(story=list(1,story),world=list(1,rates)))
rule <- function(id,x) { arity_(x,2); f <- ops[[substring(id,3)]][[str_(x[[1]])]]; need(!is.null(f)); do.call(f[[2]],arity_(x[[2]],f[[1]])) }
