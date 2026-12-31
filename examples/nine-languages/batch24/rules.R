# Checks behind eight comparisons of health studies. A request is [operation, parameters].
is_whole <- function(x,lo,hi) isnum(x)&&x>=lo&&x<=hi&&x==floor(x)
whole_in <- function(x,lo,hi) { need(is_whole(x,lo,hi)); as.numeric(x) }
wholes <- function(v,n,lo,hi) vapply(arity_(v,n),whole_in,0,lo,hi)
code <- function(x,lo,hi) if(is.null(x)) NA_real_ else whole_in(x,lo,hi)
codes <- function(v,n,hi) vapply(arity_(v,n),code,0,1,hi)
flags <- function(v,n) vapply(arity_(v,n),function(x) if(is.null(x)) NA else flag_(x),NA)
text <- function(x) { need(is.character(x)&&length(x)==1); x }
na <- function(x) if(is.na(x)) NULL else x
# Whole numbers or null, one by one.
Is <- function(...) lapply(c(...),function(x) if(is.na(x)) NULL else int(x))
percent <- function(part,all) (2000*part+all)%/%(2*all)      # tenths of a percent, half goes up
hundredths <- function(x) { number(x,0,100); n <- round(100*x); need(n/100==x); n }

path <- function(p) {
 arity_(p,3); t <- p[[1]]; overall <- hundredths(get_(t,"overall")); all_p <- share(get_(t,"global_p"))
 rate <- vapply(arity_(get_(t,"nonreturn_pct"),6),hundredths,0); test <- vapply(arity_(get_(t,"p_vs_1"),6),function(x) if(is.null(x)) NA_real_ else as.numeric(share(x)),0); watch <- vapply(list_(get_(t,"watch")),whole_in,0,1,6)
 b <- get_(t,"scheffe_upper"); need(isobj(b)); keys <- names(b); if(is.null(keys)) keys <- character(); need(all(grepl("\\A[1-6]-[1-6]\\z",keys,perl=TRUE)))
 pairs <- vapply(strsplit(keys,"-"),function(k) paste(sort(k),collapse=""),""); need(!anyDuplicated(pairs)&&!any(pairs%in%c("11","22","33","44","55","66"))); upper <- vapply(seq_along(keys),function(i) as.numeric(share(.subset2(b,i))),0)
 if(!is_whole(p[[2]],1,6)||!is_whole(p[[3]],1,6)||p[[2]]==p[[3]]) return(NULL)
 i <- p[[2]]; j <- p[[3]]; at <- match(paste0(min(i,j),max(i,j)),pairs)
 list(watch=i%in%watch,delta_pp=(rate[i]-rate[j])/100,vs_overall_pp=(rate[i]-overall)/100,global_p=all_p,vs_1_p=if(min(i,j)==1) na(test[max(i,j)]),scheffe_p_below=if(!is.na(at)) upper[at])
}

child <- function(p) {
 arity_(p,2); t <- p[[1]]; names <- names_(get_(t,"columns")); out <- list(partner_child=NULL,single_child=NULL)
 for(k in names(out)) { rows <- rows(arity_(get_(t,k),length(names)),2); x <- vapply(rows,function(r) as.numeric(number(r[[1]],-1e6,1e6)),0); m <- vapply(rows,function(r) text(r[[2]]),""); need(all(m%in%c("","\u2021","*","**","***"))&&all(x!=0|!startsWith(m,"*"))); out[[k]] <- list(x=x,m=m) }
 if(!isflag(p[[2]])) return(NULL)
 r <- out[[if(p[[2]]) "partner_child" else "single_child"]]; star <- startsWith(r$m,"*"); good <- ifelse(names%in%c("demand","disorder"),r$x<0,r$x>0); pick <- function(f) as.list(names[f])
 list(reference=if(p[[2]]) "partner_only" else "alone",gains=pick(star&good),losses=pick(star&!good),marginal=pick(r$m=="\u2021"),hypothesis=NULL)
}

theory <- function(p) {
 arity_(p,3); x <- p[[1]]; m <- p[[2]]; both <- p[[3]]
 if(!isnum(x)||x<=0||!is.character(m)||!m%in%c("","\u2020","*","**","***")||!isflag(both)) return(NULL)
 if(!startsWith(m,"*")) return("insufficient_at_05")
 if(x==1) NULL else if(both) if(x<1) "ratio_decreases" else "ratio_increases" else if(x>1) "strain_direction" else "support_or_control_direction"
}

CELL <- c("source_id","page","table","model","term","contrast_group")
SAID <- c("source_id","page","from_model","to_model","term","contrast_group","printed_p","prose")
only <- function(rows,keys,want) { f <- Filter(function(r) all(vapply(seq_along(want),function(i) get_(r,keys[i])==want[i],NA)),rows); if(length(f)==1) f[[1]] else NULL }
milli <- function(x) if(is.character(x)&&grepl("\\A-?[0-9][.][0-9]{3}\\z",x,perl=TRUE)) as.numeric(sub(".","",x,fixed=TRUE)) else NA_real_
cell <- function(data,model,term,period) {
 at <- c("H20",if(model<5) c("1027","2") else c("1030","3"),model); r <- only(get_(data,"values"),CELL,c(at,term,period)); e <- only(get_(data,"rmse"),CELL,at); if(is.null(r)||is.null(e)) return(NULL)
 x <- c(milli(get_(r,"estimate")),milli(get_(r,"se")),milli(get_(e,"rmse"))); if(anyNA(x)||x[2]<=0||x[3]<=0) NULL else x
}
# Squared points as [numerator, denominator]. Every printed number may be off by half of its last digit. The product is exact while it stays below 2^53, and above that it is refused.
edge <- function(full,less,n,d,s) { m <- 2*d+s; x <- (2*full+s)*m; y <- (2*less-s)*(2*n-s); top <- (x-y)*(x+y); need(abs(top)<=MAXC); c(top,(2000*m)^2) }
edges <- function(...) list(lower=ints(edge(...,-1)),printed=ints(edge(...,0)),upper=ints(edge(...,1)))
nested <- function(p) {
 arity_(p,5); data <- p[[1]]; part <- function(k,keys,free=NULL) for(r in list_(get_(data,k))) { for(i in keys) text(get_(r,i)); for(i in free) get_(r,i) }
 part("values",CELL,c("estimate","se")); part("rmse",CELL[1:4],"rmse"); part("reports",SAID); term <- p[[4]]; period <- p[[5]]
 if(!is_whole(p[[2]],1,8)||!is_whole(p[[3]],1,8)||!is.character(term)||!is.character(period)) return(NULL)
 i <- p[[2]]; j <- p[[3]]; if(!paste(i,j,term)%in%c("1 2 main","2 3 main","2 3 interaction","5 6 men","7 8 women")||!period%in%c("pre_gt7","pre_3_7","pre_1_3","pre_le1","post_le1","post_1_3","post_3_7","post_gt7")) return(NULL)
 page <- if(i<5) "1028" else "1029"; r <- only(get_(data,"reports"),SAID,c("H20",page,i,j,term,period)); author <- if(!is.null(r)) list(page=page,prose=get_(r,"prose"),p=if(nzchar(get_(r,"printed_p"))) get_(r,"printed_p"))
 x <- cell(data,i,term,period); y <- cell(data,j,term,period); sums <- test <- NULL
 if(!is.null(x)&&!is.null(y)) {
  f <- if(i==2) x else y; g <- if(i==2) y else x; change <- y[1]-x[1]; z <- edge(f[2],g[2],f[3],g[3],0)
  sums <- list(full_model=int(if(i==2) i else j),change=change/1000,direct=edges(f[2],g[2],f[3],g[3]),reciprocal=edges(f[2],g[2],g[3],f[3])); if(z[1]>0) test <- list(approx_abs_ratio=round(abs(change)*1000*sqrt(z[2]/z[1]))/1e6)
 }
 list(author_report=author,arithmetic=sums,difference_test=test)
}

rounding <- function(p) { arity_(p,3); if(!every(p,function(x) is_whole(x,0,1e6))||p[[2]]==0) return(NULL); n <- 2*p[[1]]; d <- 2*p[[2]]; r <- 2*p[[3]]; (n-1)*20000<=(r+1)*(d+1)&&(n+1)*20000>=(r-1)*(d-1) }
orientation <- function(p) { arity_(p,2); x <- p[[1]]; if(!isTRUE(p[[2]])||!islist(x)||length(x)!=3||!every(x,isnum)) return(NULL); v <- unlist(x)*c(1,-1,-1); as.list(ifelse(v==0,"same",ifelse(v>0,"favourable","unfavourable"))) }
risk <- function(p) { arity_(p,2); x <- p[[1]]; n <- p[[2]]
 if(!is_whole(n,1,MAXC)||!islist(x)||length(x)!=2||!every(x,function(r) islist(r)&&length(r)==3&&every(r,function(v) is_whole(v,0,n)))) return(NULL); v <- unlist(x); if(sum(v)==n) Is(v[3]+v[6],v[6],v[3]) }

ranking <- function(v,top) { x <- wholes(v,length(list_(v)),1,top); need(length(x)>0&&!anyDuplicated(x)); x }
one <- function(f) function(p) { arity_(p,1); f(p[[1]]) }
survey <- lapply(list(
 rates=function(v) { x <- wholes(v,6,0,1e7); extra <- sum(x[4:6]); n <- x[3]+extra; need(n>0&&n<=x[2]&&x[2]<=x[1]); Is(extra,n,percent(n,x[1]),percent(n,x[2])) },
 age=function(v) { n <- whole_in(v,0,130); as.list(n>=c(19,18,20,19)&n<c(80,80,65,65)) },
 screening=function(v) { x <- flags(v,3); if(anyNA(x[2:3])) NULL else int(4-2*x[2]-x[3]) },
 a02=function(v) { x <- codes(v,3,5); c(Is(6-x),if(anyNA(x[c(1,3)])) list(NULL) else list(x[1]>=4&&x[3]>=4)) },
 companions=function(v) { x <- ranking(v,12); x[x==8] <- 2; list(int(x[1]),ints(sort(unique(x)))) },
 concordance=function(v) { arity_(v,3); o <- mapply(function(r,top,first) { arity_(r,2); x <- ranking(r[[1]],top); last <- top+first; w <- whole_in(r[[2]],1,last); if(w==last||first&&w==6) return(NA); at <- match(w-(first&&w>6),x); if(is.na(at)) 0 else if(at==1) 2 else 1 },v,c(12,20,25),c(TRUE,FALSE,FALSE)); Is(o,sum(o)) },
 gap=function(v) { x <- wholes(v,3,0,1000); list(int(x[2]-x[1]),abs(x[2]-x[1])==x[3]) },
 a11=function(v) { arity_(v,2); if(whole_in(v[[1]],1,9)==9) { need(is.null(v[[2]])); return(NULL) }; need(!is.null(v[[2]])); x <- codes(v[[2]],9,5); i <- c(1,3,4,6); y <- x; y[i] <- 6-x[i]; list(Is(y[c(1:4,6:8)]),na(x[5]==2)) },
 chronic=function(v) { x <- codes(v,13,2); yes <- sum(x==2,na.rm=TRUE); Is(pmin(4,c(yes,yes+sum(is.na(x))))) },
 c3=function(v) { x <- codes(v,11,4); look <- na(x[6]==3); x <- x[-6]; raw <- sum(x); c(Is(raw,raw+10-2*(x[5]+x[8])),list(look)) },
 loneliness=function(v) Is(5-codes(v,3,4)),
 support=function(v) lapply(seq_along(arity_(v,4)),function(i) { from <- if(i<4) c(0,1,3,5,10) else c(0,1,3,6,11,21); k <- code(v[[i]],1,length(from)); if(is.na(k)) NULL else Is(from[k],from[k+1]-1) }),
 indicators=function(v) { top <- c(5,5,5,5,10,4,4,5,5,5,5,6,10,5); x <- mapply(function(x,t) code(x,if(t==10) 0 else 1,t),arity_(v,14),top); turned <- c(1:4,6,8,14); x[turned] <- top[turned]+1-x[turned]; Is(x) },
 external=function(v) Is(6-codes(v,3,5)[c(3,1,2)]),
 directions=function(v) { x <- vapply(arity_(v,4),wholes,numeric(7),7,-1,1); w <- unname(which(x!=outer(c(1,-1,1,1,1,-1,-1),c(1,-1,-1,-1)),arr.ind=TRUE)); lapply(seq_len(nrow(w)),function(i) Is(w[i,2],c(1:4,6:8)[w[i,1]])) },
 targeted=function(v) { x <- wholes(v,4,0,1000); c(Is(x[1:3]-x[4]),list(x[3]>200)) },
 paths=function(v) { x <- wholes(v,5,-1e4,1e4); a <- x[2]*x[3]; b <- x[4]*x[5]; Is(100*x[1],a,b,a+b,100*x[1]+a+b) }
),one)

episodes <- list(
 classify=function(p) { arity_(p,2); k <- whole_in(p[[1]],1,6); d <- flags(p[[2]],3); w <- cbind(rep(0:1,each=4),rep(0:1,each=2,times=2),rep(0:1,times=4)); w <- w[apply(w,1,function(r) all(r==d,na.rm=TRUE)),,drop=FALSE]; n <- range(rowSums(w))
  list(group=na(c("alone","close","close","organized","organized",NA)[k]),possible=as.list(apply(w,1,paste,collapse="")),lower=int(n[1]),upper=int(n[2]),overlap=as.list(n>=2)) },
 compare=one(function(v) { x <- wholes(v,3,-1e4,1e4); list(direction=Is(sign(x)),residual=int(sum(x))) })
)

kind <- function(partner,child,other) (if(partner) 1 else 5)+child+2*other
change <- function(a,b) if(a!=1&&a!=5) 3 else if(a==b) 0 else if(a==1&&b==5) 2 else 1
home <- function(v) { x <- wholes(v,4,0,1e4); need(x[1]<2); c(1+sum(x),kind(x[1]==1,x[2]>0,x[3]+x[4]>0),x[3:4]) }
between <- function(u,v) { a <- u[2]; b <- v[2]; s <- change(a,b); w <- 10*a+b; Is(v[1]-u[1],a,b,s,if(a==b) 0 else if(w==21) 2 else if(w%in%c(24,68)&&v[3]>0&&v[4]==0) 1 else s) }
fraction <- function(q) { if(anyNA(q)) return(NULL); a <- abs(q[1]); b <- q[2]; while(b) { r <- a%%b; a <- b; b <- r }; Is(q/a) }
plots <- list(complexity=list(list(c(0,-2,4),c(0,-9,22),c(0,-8,-29),matrix(0,3,2)),list(c(0,1,11),c(0,-11,23),c(0,0,-19),cbind(c(0,-16,-12),c(0,-23,-42)))),
 size=list(list(c(0,-3,3),c(0,-8,22),c(0,-8,-29),matrix(0,3,2)),list(c(0,0,9),c(0,-11,22),c(0,1,-18),cbind(c(0,-15,-17),c(0,-24,-36)))))
plot_ <- function(axis,model) { need(text(axis)%in%names(plots)); plots[[axis]][[whole_in(model,1,2)]] }
homes <- list(
 living=function(p) { arity_(p,3); int(if(every(p,isflag)) kind(p[[1]],p[[2]],p[[3]]) else 0) },
 change=function(p) { arity_(p,2); int(if(every(p,function(x) is_whole(x,1,8))) change(p[[1]],p[[2]]) else 4) },
 roster=one(function(v) Is(home(v)[1:2])),
 observed=function(p) { arity_(p,2); between(home(p[[1]]),home(p[[2]])) },
 panel=function(p) { arity_(p,2); w <- lapply(p,function(x) list(k=heads(keyed(x,2)),h=lapply(x,function(r) home(r[[2]])))); a <- w[[1]]; b <- w[[2]]; at <- match(a$k,b$k)
  list(lapply(which(!is.na(at)),function(i) list(a$k[i],between(a$h[[i]],b$h[[at[i]]]))),as.list(a$k[is.na(at)]),as.list(b$k[!b$k%in%a$k])) },
 needs=function(p) { x <- vapply(arity_(p,2),function(w) { arity_(w,2); c(code(w[[1]],-1e7,1e7),code(w[[2]],1,1e7)) },numeric(2)); u <- x[,1]; v <- x[,2]; low <- function(q) if(anyNA(q)) NULL else q[1]<q[2]
  list(fraction(u),fraction(v),fraction(c(v[1]*u[2]-u[1]*v[2],u[2]*v[2])),low(u),low(v)) },
 trend=one(function(v) { x <- wholes(v,3,1,1e7); m <- x[1:2]; Is((2000*(x[3]-m)+m)%/%(2*m),100*x[2]-112*x[1]) }),
 totals=function(p) { arity_(p,2); n <- wholes(p[[1]],3,0,1e6); r <- wholes(p[[2]],3,0,1000); need(sum(n)>0); Is(sum(n),n[2]+n[3],percent(n[2]+n[3],sum(n)),r[2]+r[3],sum(r)-1000) },
 relative_deltas=one(function(v) { x <- wholes(v,3,-1e4,1e4); Is(sign(x[2]),x[2:3]-x[1]) }),
 linear=function(p) { arity_(p,3); c1 <- plot_(p[[1]],p[[2]]); later <- p[[2]]-1; x <- mapply(whole_in,arity_(p[[3]],10),c(0,0,0,0,0,0,-1e4,-100,0,1),c(2,2,2,130,1,1,1e4,100,1,1e4)); g <- x[3]+1
  int(100*(674-3*later+c1[[1]][x[1]+1]+c1[[2]][x[2]+1]+c1[[3]][g]+(if(x[1]) c1[[4]][g,x[1]] else 0)+sum(x[c(4,5,6,8,9,10)]*c(-1,-9,32,9,-9,2+later)))+39*x[7]) },
 comparisons=function(p) { arity_(p,4); c1 <- plot_(p[[1]],p[[2]]); g <- whole_in(p[[3]],0,2); m <- whole_in(p[[4]],1,2); extra <- c1[[4]][g+1,m]; within <- c1[[1]][m+1]+extra; own <- c1[[3]][g+1]; Is(if(p[[2]]==2&&g>0) extra else NA,within,own+within,own+extra) },
 percentage=one(function(v) int(floor(1000*expm1(whole_in(v,-500,500)/100)+.5)))
)

groups <- list(H08=list(path=path),H09=list(child=child),H12=list(theory=theory),nested=list(nested=nested),scale=list(rounding=rounding,orientation=orientation,risk=risk),H31=survey,H33=episodes,H34=homes)
rule <- function(id,x) { arity_(x,2); f <- groups[[substring(id,12)]][[str_(x[[1]])]]; need(!is.null(f)); f(x[[2]]) }
