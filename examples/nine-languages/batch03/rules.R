# Fixed-point numbers are columns of digit groups in base 1e7, 17 groups after the point and 11 before it.
# Every group lies between -B/2 and B/2, and all products stay below 2^53.
B <- 1e7; F0 <- 17; TT <- 28
settle <- function(m) { carry <- 0; for(l in seq_len(TT)) { t <- m[l,]+carry; carry <- floor(t/B+0.5); m[l,] <- t-carry*B }; if(any(carry!=0)) stop("range"); m }
fixed <- function(n) { m <- matrix(0,TT,length(n)); m[F0+1,] <- n; settle(m) }
real1 <- function(m) apply(m,2,function(v) sum(rev(v*B^(seq_len(TT)-1-F0))))
digits_ <- function(r) { o <- numeric(TT); for(l in TT:1) { u <- B^(l-1-F0); o[l] <- round(r/u); r <- r-o[l]*u }; o }
# Multiplying by t is a matrix product with the shifted digit groups of t.
by <- function(t) { d <- outer(seq_len(TT),seq_len(TT),"-")+F0+1; o <- matrix(0,TT,TT); ok <- d>=1&d<=TT; o[ok] <- t[d[ok]]; o }
# The coefficients of det(tI-M) and of adj(tI-M)1, multiplied by factorials so that nothing has to be divided.
# Newton steps on t start above every root. The step itself needs only a few digits.
leading <- function(w) {
 n <- nrow(w); if(!n) return(numeric()); eye <- as.vector(diag(n)); b <- fixed(eye); co <- vector("list",n+1); co[[n+1]] <- fixed(factorial(n)); v <- vector("list",n)
 for(k in 1:n) {
  v[[n-k+1]] <- settle(t(apply(b,1,function(x) rowSums(matrix(x,n))*(factorial(n-1)/factorial(k-1))))|>matrix(nrow=TT))
  a <- settle(t(apply(b,1,function(x) as.vector(w%*%matrix(x,n))))|>matrix(nrow=TT)); tr <- settle(matrix(rowSums(a[,eye==1,drop=FALSE])))
  co[[n-k+1]] <- settle(-tr*(factorial(n)/factorial(k))); b <- settle(a*k-tr%*%eye)
 }
 t0 <- fixed(max(rowSums(w))); stride <- 2
 for(step in 1:2000) {
  m <- by(t0[,1]); p <- co[[n+1]]; q <- fixed(0); for(e in n:1) { q <- settle(m%*%q+p); p <- settle(m%*%p+co[[e]]) }
  r <- real1(p); if(r<0) stride <- 1 # a double step went past the leading root
  d <- stride*r/real1(q); t0 <- settle(t0-digits_(d))
  if(abs(d)<=1e-70) { m <- by(t0[,1]); y <- fixed(rep(0,n)); for(e in n:1) y <- settle(m%*%y+v[[e]]); y <- real1(y); return(y/max(y)) }
 }
 stop("no end of the steps")
}
project <- function(x) {
 arity_(x,2); year <- whole(x[[2]]); r <- rows(x[[1]],3); f <- data.frame(c=heads(r),p=strs(r,2),y=nums(r,3,whole)); need(!anyDuplicated(f)); f <- unique(f[f$y<=year&f$y>=year-2,1:2])
 k <- sorted(unique(f$c)); n <- length(k); need(n>=1&&n<=12); a <- outer(k,unique(f$p),Vectorize(function(i,j) as.numeric(any(f$c==i&f$p==j)))); w <- a%*%t(a); diag(w) <- 0
 shared <- list(); for(i in seq_len(n)) for(j in seq_len(n)) if(i<j&&w[i,j]>0) shared[[length(shared)+1]] <- list(k[i],k[j],int(w[i,j]))
 on <- rowSums(w)>0; if(length(components(w>0,on))>1) return(list(shared=shared,centrality=NULL))
 v <- numeric(n); v[on] <- leading(w[on,on,drop=FALSE]); list(shared=shared,centrality=lapply(seq_len(n),function(i) list(k[i],v[i])))
}
status <- function(x) {
 arity_(x,2); w <- number(x[[2]],0); casts <- lapply(list_(x[[1]]),names_); k <- sorted(unique(as.character(unlist(casts)))); n <- length(k); need(n>=1&&n<=12); g <- matrix(0,n,n)
 for(s in casts) for(i in seq_along(s)) g[match(s[i],k),match(s[-seq_len(i)],k)] <- 1
 m <- cbind(diag(n)-w*g,1); for(p in 1:n) { need(m[p,p]>1e-12); for(i in 1:n) { f <- m[i,p]/m[p,p]; if(i!=p&&f!=0) m[i,] <- m[i,]-f*m[p,] } }
 lapply(1:n,function(i) list(k[i],m[i,n+1]/m[i,i],int(sum(g[i,]))))
}
rules <- list(C01.project=project,C02.status=status)
rule <- function(id,x) rules[[substring(id,3)]](x)
