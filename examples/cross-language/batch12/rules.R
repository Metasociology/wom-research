kind <- function(v) { s <- count_(v,2); need(s>0); s }
sizes <- function(g) ints(sort(as.numeric(lengths(g))))
structure_ <- function(x) {
 arity_(x,2); who <- names_(x[[1]]); t <- rows(x[[2]],3); k <- nums(t,3,kind); every <- graph(who,t); strong <- graph(who,t[k==2]); deg <- rowSums(strong); g <- components(strong)
 open <- function(m) { n <- 0; for(a in seq_along(who)) { s <- which(strong[a,]); n <- n+sum(!m[s,s,drop=FALSE]&row(diag(length(s)))>col(diag(length(s)))) }; int(n) }
 odd <- list(); for(v in t[k==2]) { i <- at_(who,v[[1]]); j <- at_(who,v[[2]]); if(deg[i]+deg[j]>2&&!any(every[i,]&every[j,])) odd <- c(odd,list(sorted(who[c(i,j)]))) }
 if(length(odd)) odd <- odd[order(vapply(odd,`[`,"",1),vapply(odd,`[`,"",2),method="radix")]
 list(forbidden=open(every),strongForbidden=open(strong),exceptions=lapply(odd,as.list),groups=sizes(components(every)),strongGroups=sizes(g),cliques=all(vapply(g,function(m) all(deg[m]==length(m)-1),TRUE)))
}
transmission <- function(x) {
 arity_(x,4); who <- names_(x[[1]]); t <- rows(x[[2]],3); m <- length(t); need(m<=12); k <- nums(t,3,kind); p <- number(x[[3]],0,1); need(p>0&&p<1); steps <- if(is.null(x[[4]])) m else whole(x[[4]]); graph(who,t)
 a <- vapply(t,function(v) at_(who,v[[1]]),1L); b <- vapply(t,function(v) at_(who,v[[2]]),1L); used <- unique(c(a,b)); a <- match(a,used); b <- match(b,used)
 # One row for each set of working ties, one column for each tie. Pairs in reach are followed for all sets at once.
 set <- 0:(2^m-1); on <- matrix(vapply(seq_len(m),function(i) set%/%2^(i-1)%%2==1,logical(2^m)),2^m); r <- numeric(2^m)
 for(s in seq_along(used)) { seen <- matrix(FALSE,2^m,length(used)); seen[,s] <- TRUE; j <- 0
  while(j<steps) { now <- seen; for(i in seq_len(m)) { now[,b[i]] <- now[,b[i]]|on[,i]&seen[,a[i]]; now[,a[i]] <- now[,a[i]]|on[,i]&seen[,b[i]] }; if(all(now==seen)) break; seen <- now; j <- j+1 }
  r <- r+rowSums(seen)-1 }
 n <- rowSums(on); chance <- function(k,n) p^k*(1-p)^(n-k)
 # What each tie adds, without subtracting two totals.
 loss <- vapply(seq_len(m),function(i) { z <- which(!on[,i]); p*summed((r[z+2^(i-1)]-r[z])/2*chance(n[z],m-1)) },0)
 list(pairs=summed(r/2*chance(n,m)),weakLoss=mean_(loss[k==1]),strongLoss=mean_(loss[k==2]))
}
rules <- list(F02.structure=structure_,F02.transmission=transmission)
rule <- function(id,x) rules[[substring(id,3)]](x)
