# Fourteen comparisons of health studies. A request is [operation, parameters].
STARS <- c("","*","**","***"); PLUS <- c(STARS,"+")
wide <- function(x) number(x,-1e300,1e300)
code <- function(x,lo,hi) { number(x,lo,hi); need(x==floor(x)); x }
some <- function(x,lo,hi) if(is.null(x)) NA_real_ else code(x,lo,hi)
word <- function(x,of) { need(is.character(x)&&length(x)==1&&x%in%of); x }
printed <- function(x,k) { number(x,-1e6,1e6); need(round(x*10^k)/10^k==x); x }
less <- function(a,b) exact(a,1,b,-1)
star <- function(m) startsWith(m,"*")
na <- function(x) if(is.na(x)) NULL else x
half_up <- function(a,b) (2*a+b)%/%(2*b)
# Pairs of a number and its mark as x and m.
marked <- function(rows,of) { for(r in rows) { arity_(r,2); wide(r[[1]]); word(r[[2]],of) }; list(x=vapply(rows,function(r) as.numeric(r[[1]]),0),m=vapply(rows,function(r) r[[2]],"")) }
# f on every value of an object, whose names must not be empty.
table_ <- function(v,f) { need(isobj(v)); n <- names(v); if(is.null(n)) n <- character(); need(all(nzchar(n))); structure(lapply(seq_along(n),function(i) f(.subset2(v,i))),names=n) }
one <- function(f) function(p) f(arity_(p,1)[[1]])
many <- function(n,f) function(p) do.call(f,arity_(p,n),quote=TRUE)
# Null for a value that the rule refuses.
loose <- function(f) function(p) tryCatch(f(p),reject=function(e) NULL)

marks <- function(v) { r <- marked(arity_(v,4),STARS); up <- (r$x>0&star(r$m))[-1]; both <- up[1]&&up[2]; list(star(r$m[1]),up[1],up[2],up[3],NULL,list("1a"=if(both) TRUE,"1b"=if(both) FALSE)) }
deficit <- function(v) { x <- vapply(arity_(v,6),printed,0,5); list(max(x[1:2])<0&&x[3]>0,exact(x[3],1,x[4],1),x[5]<0,x[6]>0) }
family <- function(v) { x <- vapply(arity_(v,2),whole,0); int(x[2]-x[1]) }
means <- function(v) { x <- vapply(arity_(v,4),printed,0,6); a <- less(x[2],x[1]); b <- less(x[4],x[3]); list(a,b,abs(b)>abs(a)) }
lost <- function(v) { arity_(v,3); list(int(code(v[[1]],0,1e7)),number(v[[2]],0,100),number(v[[3]],0,100),NULL) }
dimensions <- function(v) { arity_(v,5); n <- vapply(v[1:3],whole,0); p <- number(v[[4]]); q <- number(v[[5]]); list(int(sum(n)),p>0&&q<0,abs(p)<1&&abs(q)<1,NULL,if(all(n==c(5,3,5))) list("PRQ","NRQ","shared_activities")) }
single <- function(p) { r <- marked(list(p[[1]]),STARS); u <- word(p[[2]],c("IRR","B")); line <- if(u=="IRR") 1 else 0; need(line==0||r$x>0); list(u,r$x,r$m,if(r$x==line) "equal" else if(r$x>line) "above" else "below",NULL) }
pairs_ <- function(v) {
 t <- table_(v,identity); r <- marked(t,STARS); k <- names(t); if(!length(k)) return(structure(list(),names=character())); need(all(grepl("\\A(?s)[MF]/(.*/)?(IRR|B)\\z",k,perl=TRUE))); need(all(r$x>0|!grepl("IRR\\z",k,perl=TRUE)))
 man <- substr(k,1,1)=="M"; name <- substring(k,3); at <- match(name[man],name[!man]); need(!anyNA(at)); structure(Map(function(a,b) list(a,b,NULL),unname(r$m[man]),unname(r$m[!man][at])),names=name[man])
}

PLACE <- c("street","park","high","center")
# Sites as columns.
sites_ <- function(rows,lo,hi) { list_(rows); for(r in rows) { arity_(r,4); code(r[[1]],lo,hi); word(r[[2]],PLACE); some(r[[3]],1,50); code(r[[4]],0,6) }
 list(id=nums(rows,1,identity),place=strs(rows,2),people=opts(rows,3,identity),sum=nums(rows,4,identity)) }
places <- function(rows,join,total) {
 s <- sites_(rows,1,26); need(length(s$id)>0&&!anyDuplicated(s$id)); total <- some(total,1,50); if(join) s$place[s$place=="center"] <- "high"
 g <- lapply(split(seq_along(s$id),s$place),function(i) { n <- s$people[i]; list(n=n,k=s$sum[i],known=sum(n,na.rm=TRUE),blank=sum(is.na(n)),people=sum(n)) })
 if(!is.na(total)) { need("park"%in%names(g)); p <- g$park; need(if(p$blank) total>=p$known+p$blank else total==p$known); g$park$people <- total }
 g
}
sites <- function(rows,join,total) lapply(places(rows,flag_(join),total),function(g) { n <- length(g$k); list(int(n),int(sum(g$k)),sum(g$k)/n,int(sum(g$k>2)),int(g$known),int(g$blank),na(g$people/n)) })
figure <- function(rows,join,total) lapply(places(rows,flag_(join),total),function(g) { n <- length(g$k); list(half_up(100*sum(g$k),n)/100,na(half_up(10*g$people,n)/10)) })
people <- function(rows,total) { g <- places(rows,TRUE,total); need(is.null(total)||g$park$blank==1); lapply(g,function(g) if(is.na(g$people)) list(NULL,NULL) else { n <- g$n; n[is.na(n)] <- g$people-g$known; ints(c(sum(n*g$k),g$people)) }) }
is_digits <- function(t) grepl("\\A[0-9]+\\z",t,perl=TRUE)
layout <- function(v) {
 page <- lapply(arity_(v,2),function(p) { need(length(list_(p))>0); for(w in p) { arity_(w,3); number(w[[1]],-1e6,1e6); number(w[[2]],-1e6,1e6); need(is.character(w[[3]])) }; list(z=complex(real=nums(p,1,identity),imaginary=nums(p,2,identity)),t=vapply(p,function(w) w[[3]],"")) })
 only <- function(t) { i <- which(page[[1]]$t==t); need(length(i)==1); page[[1]]$z[i] }
 origin <- only("A"); unit <- (only("SUM")-origin)/6; need(unit!=0)
 # Complex division moves A to zero and turns the page so that one step to the right is the distance of two columns.
 turn <- function(z) (z-origin)/unit
 column <- turn(vapply(c("A","B","C","D","E","F","SUM"),only,0i)); need(all(abs(Re(column)-0:6)<.2&abs(Im(column))<.15)); count <- Re(turn(only("Participants"))); place <- Re(turn(only("Gathering/interview")))
 page <- lapply(page,function(p) list(x=Re(turn(p$z)),y=Im(turn(p$z)),t=p$t)); left <- with(page[[1]],x[t=="location"&x<count]); need(length(left)==1&&left<count-1&&count< -1&&Re(column[7])+2<place)
 out <- list(); id <- numeric()
 for(k in 1:2) {
  p <- page[[k]]; at <- which(is_digits(p$t)&abs(p$x-left)<.2&(k==2|p$y>.2)); need(length(at)>0); value <- rep(NA_real_,length(p$t)); d <- is_digits(p$t); value[d] <- as.numeric(p$t[d])
  for(i in at) {
   need(value[i]<1e9); row <- abs(p$y-p$y[i])<.16; cell <- function(x) { w <- which(row&abs(p$x-x)<.2); if(!length(w)) return(NA_real_); need(length(w)==1&&d[w]); value[w] }
   n <- cell(count); m <- vapply(Re(column),cell,0); need(is.na(n)||n>=1&&n<=50); need(all(is.na(m[1:6])|m[1:6]==1)); k6 <- sum(!is.na(m[1:6])); need(!is.na(m[7])&&m[7]==k6)
   w <- which(row&abs(p$x-place)<1.28); name <- match(paste(p$t[w[order(p$x[w])]],collapse=" "),c("Neighborhood street","Public park","Park (in high-rise)","Senior center")); need(!is.na(name))
   id <- c(id,value[i]); out[[length(out)+1]] <- list(int(value[i]),PLACE[name],int(na(n)),int(k6))
  }
 }
 out[order(id)]
}
agree <- function(a,b) {
 a <- sites_(a,0,999999999); b <- sites_(b,0,999999999); i <- a$id; j <- sort(b$id); need(!anyDuplicated(j)&&!is.unsorted(i))
 if(!identical(as.numeric(i),as.numeric(j))) return(list("sites",int(length(i)),int(length(j)),ints(setdiff(j,i)),ints(setdiff(i,j)),ints(unique(i[duplicated(i)]))))
 at <- match(i,b$id)
 for(r in seq_along(i)) for(f in 2:4) { u <- a[[f]][r]; w <- b[[f]][at[r]]; if(!identical(u,w)) { show <- if(f==2) identity else function(x) int(na(x)); return(list("cell",int(i[r]),c("place","participants","SUM")[f-1],show(u),show(w))) } }
 NULL
}

visits <- function(v) { arity_(v,3); list(wide(v[[1]])<0,star(word(v[[2]],STARS)),word(v[[3]],c("2weeks","12months"))) }
five <- function(v) marked(arity_(v,5),PLUS)
signs <- function(r,more) { use <- star(r$m)|more&r$m=="+"; list(any(r$x[use]<0),any(r$x[use]>0)) }
tally <- function(v) { t <- as.logical(unlist(table_(v,flag_))); ints(c(sum(t),sum(!t))) }
groups_ <- function(rows,said) { s <- table_(said,flag_); r <- table_(rows,five); structure(lapply(names(r),function(k) list(signs(r[[k]],FALSE),signs(r[[k]],TRUE),if(k%in%names(s)) s[[k]])),names=names(r)) }
age <- function(a,b) list(word(a,c("lower","higher"))!=word(b,c("lower","higher")),NULL)
facets <- function(v) table_(v,function(r) { keyed(r,3); for(x in r) wide(x[[2]]); lapply(Filter(function(x) star(word(x[[3]],STARS)),r),function(x) x[[1]]) })
# Coefficients of exercise, depression and health in ten-thousandths. Work is the reference.
RETIRED <- list(main_FE=list(nonretired=c(0,0,0),not_retired=c(0,0,0),retired=c(1457,4622,1525)),restricted_three=list(worker=c(0,0,0),retired=c(1515,3513,1418),seeker=c(1063,9380,1501)))
comparison <- function(p) { t <- RETIRED[[word(p[[1]],names(RETIRED))]]; as.list((t[[word(p[[2]],names(t))]]-t[[word(p[[3]],names(t))]])/1e4) }
labels_ <- function(v) { x <- vapply(arity_(v,3),function(x) sign(wide(x)),0); list(if(x[1]>0) "exercise_up" else "exercise_not_up",if(x[2]>0) "depression_up" else "depression_not_up",c("health_better","unchanged","health_worse")[x[3]+2]) }
direction <- function(b,good,bad) { number(b); need(number(good)!=number(bad)); if(b==0) "unchanged" else if((b>0)==(bad>good)) "health_worse" else "health_better" }
care <- function(u,v) { h <- vapply(c(arity_(u,2),arity_(v,2)),function(x) as.numeric(number(x,0,168)),0); w <- less(h[3],h[1]); m <- less(h[4],h[2]); list(gap=list(less(h[2],h[1]),less(h[4],h[3])),change=list(w,m),growth=list(ratio(w,h[1]),ratio(m,h[2])),ratio=list(ratio(h[2],h[1]),ratio(h[4],h[3]))) }
margin <- function(p) {
 g <- list_(p[[1]]); need(length(g)%in%1:2); g <- vapply(g,function(r) vapply(arity_(r,4),code,0,-1000,1000),numeric(4)); at <- rbind(0,g[1,],g[3,],g[3,]+g[2,]); need(all(g[2,]-g[1,]==g[4,]-g[3,])&&all(apply(at,2,max)-apply(at,2,min)<=1000))
 m <- rowMeans(g); a <- abs(m); list(as.list(m),(a[1]+a[2]-a[3]-a[4])/2,min(a[1:2])>max(a[3:4]))
}
answers <- function(p) { f <- lapply(p[1:2],function(x) if(is.null(x)) NA else flag_(x)); k <- sum(vapply(p[3:4],some,0,1,5)<=3); list(int(na(k)),if(isTRUE(f[[1]])) "rested" else if(isFALSE(f[[1]])&&isTRUE(f[[2]])&&!is.na(k)) c("risk","border","insufficient")[k+1]) }
strata <- function(p) { x <- vapply(c(arity_(p[[1]],2),arity_(p[[2]],2),p[3]),code,0,0,100); ints(x[c(1,4,4,3,4)]-x[c(5,5,1,1,2)]) }
risk_gap <- function(p) { x <- vapply(arity_(p[[1]],2),code,0,0,1000); int(x[1]-x[2]) }
rest <- function(v) { r <- lapply(arity_(v,2),function(r) vapply(arity_(r,3),whole,0)); n <- c(sum(r[[1]]),r[[2]]); need(sum(n)>0); ints(c(n,half_up(1000*n,sum(n)))) }
classes <- function(p) {
 for(v in p) { arity_(v,6); number(v[[1]],1,5); wide(v[[2]]); word(v[[3]],STARS); str_(v[[4]]); str_(v[[5]]); code(v[[6]],1,MAXC) }
 a <- p[[1]]; b <- p[[2]]; if(!identical(a[4:6],b[4:6])) NULL else list(a[[1]]<b[[1]]&&a[[2]]<b[[2]],star(a[[3]]),star(b[[3]]),less(a[[2]],b[[2]]),NULL)
}
classes_ <- function(a,b) { p <- c(list(a),list(b)); r <- loose(classes)(p); if(!is.null(r)) for(v in p) printed(v[[2]],8); r }

relaxed <- function(n,f) function(p) { arity_(p,n); loose(f)(p) }
OPS <- list(H01=list(marks=one(marks)),H03=list(deficit=one(deficit),family=one(family)),H07=list(means=one(means),lost=one(lost)),H10=list(dimensions=one(dimensions)),H13=list(single=relaxed(2,single),pairs=one(pairs_)),
 H15=list(sites=many(3,sites),figure=many(3,figure),people=many(2,people),layout=one(layout),agree=many(2,agree)),H16=list(visits=one(visits)),H22=list(domains=relaxed(2,function(p) signs(five(p[[1]]),flag_(p[[2]]))),tally=one(tally),groups=many(2,groups_)),
 H24=list(age=many(2,age),facets=one(facets)),H26=list(comparison=relaxed(3,comparison),labels=one(labels_),direction=many(3,direction)),H27=list(care=many(2,care)),H28=list(margin=relaxed(1,margin)),
 H29=list(printed=relaxed(4,answers),strata=relaxed(3,strata),risk_gap=relaxed(1,risk_gap),rest=one(rest)),H30=list(classes=many(2,classes_)))
rule <- function(id,x) { arity_(x,2); f <- OPS[[substring(id,12)]][[str_(x[[1]])]]; need(!is.null(f)); f(x[[2]]) }
