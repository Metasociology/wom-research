# Raw JSON reader and typed JSON writer. One request per line: ["id",[arguments]].
# Arrays are lists, null is NULL, numbers are doubles. int() marks integers on output.
reject <- function() stop(structure(list(message="domain",call=NULL),class=c("reject","error","condition")))
need <- function(ok) { if(!isTRUE(ok)) reject(); invisible(TRUE) }
MAXC <- 9007199254740991
unescape <- function(s) {
 if(!grepl("\\",s,fixed=TRUE)) return(s)
 out <- character(); ch <- strsplit(s,"")[[1]]; i <- 1L
 hex <- function(k) strtoi(paste(ch[k:(k+3L)],collapse=""),16L)
 while(i<=length(ch)) {
  if(ch[i]!="\\") { out <- c(out,ch[i]); i <- i+1L; next }
  e <- ch[i+1L]
  if(e=="u") {
   u <- hex(i+2L); i <- i+6L
   if(u>=0xD800&&u<0xDC00) { u <- 0x10000+(u-0xD800)*1024+hex(i+2L)-0xDC00; i <- i+6L }
   if(u==0) stop("text in R cannot hold U+0000")      # dropping it would make two names one
   out <- c(out,intToUtf8(u))
  } else { out <- c(out,switch(e,n="\n",t="\t",r="\r",b="\b",f="\f",e)); i <- i+2L }
 }
 paste(out,collapse="")
}
parse_json <- function(s) {
 tk <- regmatches(s,gregexpr("\"(?:[^\"\\\\]|\\\\.)*\"|[][{},:]|[^][{},:\" \t\r\n]+",s,perl=TRUE))[[1]]
 p <- 0L
 value <- function() {
  p <<- p+1L; t <- tk[p]
  if(t=="[") {
   out <- list(); n <- 0L
   if(tk[p+1L]=="]") { p <<- p+1L; return(out) }
   repeat { v <- value(); n <- n+1L; if(is.null(v)) out[n] <- list(NULL) else out[[n]] <- v
    p <<- p+1L; if(tk[p]=="]") return(out); if(tk[p]!=",") stop("json") }
  }
  if(t=="{") {
   out <- list(); nm <- character()
   if(tk[p+1L]=="}") { p <<- p+1L; return(structure(list(),class="obj")) }
   repeat { p <<- p+1L; k <- unescape(substr(tk[p],2,nchar(tk[p])-1)); p <<- p+1L
    v <- value(); j <- match(k,nm); if(is.na(j)) { nm <- c(nm,k); j <- length(nm) }
    out[j] <- list(v)
    p <<- p+1L; if(tk[p]=="}") return(structure(out,names=nm,class="obj")); if(tk[p]!=",") stop("json") }
  }
  if(substr(t,1,1)=="\"") return(unescape(substr(t,2,nchar(t)-1)))
  switch(t,null=NULL,true=TRUE,false=FALSE,{ x <- suppressWarnings(nearest(t)); if(is.na(x)) stop("json"); x })
 }
 v <- value(); if(p!=length(tk)) stop("json"); v
}
isnum <- function(x) is.numeric(x)&&length(x)==1&&is.finite(x)
iscount <- function(x,m=MAXC) isnum(x)&&x>=0&&x<=m&&x==floor(x)
isbit <- function(x) iscount(x,1)
isflag <- function(x) is.logical(x)&&length(x)==1&&!is.na(x)
isname <- function(x) is.character(x)&&length(x)==1&&nzchar(x)
islist <- function(x) is.list(x)&&!inherits(x,"obj")
isobj <- function(x) inherits(x,"obj")
real_ <- function(x) { need(isnum(x)); x }
count_ <- function(x,m=MAXC) { need(iscount(x,m)); x }
bit_ <- function(x) count_(x,1)
flag_ <- function(x) { need(isflag(x)); x }
str_ <- function(x) { need(isname(x)); x }
list_ <- function(x) { need(islist(x)); x }
arity_ <- function(x,n) { need(islist(x)&&length(x)==n); x }
get_ <- function(x,k) { need(isobj(x)&&k%in%names(x)); .subset2(x,k) }
every <- function(xs,f) all(vapply(xs,function(v) isTRUE(f(v)),NA))
col_ <- function(rows,i) if(length(rows)) unlist(lapply(rows,`[[`,i)) else numeric()
int <- function(x) if(is.null(x)) NULL else structure(as.numeric(x),class="int")
ints <- function(x) lapply(unname(as.list(x)),int)
ratio <- function(a,b) if(b==0) NULL else a/b
mean_ <- function(x) if(length(x)) sum(x)/length(x) else NULL
quote_ <- function(s) { s <- gsub("\\","\\\\",s,fixed=TRUE); s <- gsub("\"","\\\"",s,fixed=TRUE); if(grepl("[\001-\037]",s)) for(k in 1:31) s <- gsub(intToUtf8(k),sprintf("\\u%04x",k),s,fixed=TRUE); paste0("\"",s,"\"") }
# as.numeric can end one step away from the float nearest to a decimal. Both neighbours are compared with it over 30 digits.
# When both are as far to within a hundredth, sprintf is not exact enough. Then every digit of the middle is worked out.
halfway <- function(y,k,e) {
 step <- y[2]-y[1]; m <- y[1]/step; turn <- 1-log2(step); times <- function(d,f) { d <- d*f; over <- 0; for(j in seq_along(d)) { v <- d[j]+over; d[j] <- v%%10; over <- v%/%10 }; if(over>0) c(d,over) else d }
 d <- times(rev(as.numeric(strsplit(sprintf("%.0f",m),"")[[1]])),2); d[1] <- d[1]+1      # the middle is d halves of a step
 for(j in seq_len(abs(turn))) d <- times(d,if(turn>0) 5 else 2)
 top <- length(d)-1-max(turn,0); if(top!=e) return(if(top>e) y[1] else y[2])
 k <- as.numeric(strsplit(k,"")[[1]]); n <- max(length(d),length(k)); z <- c(k,numeric(n-length(k)))-c(rev(d),numeric(n-length(d))); j <- which(z!=0)
 if(length(j)) (if(z[j[1]]<0) y[1] else y[2]) else if(m%%2==0) y[1] else y[2]
}
nearest <- function(t) {
 x <- as.numeric(t); if(!grepl("[.eE]",t)||!is.finite(x)||x==0) return(x)
 p <- strsplit(tolower(sub("^[-+]","",t)),"e")[[1]]; m <- strsplit(p[1],".",fixed=TRUE)[[1]]; d <- paste(m,collapse=""); k <- sub("^0+","",d)
 if(nchar(k)>30) return(x)
 e <- (if(length(p)>1) as.numeric(p[2]) else 0)+nchar(m[1])-1-(nchar(d)-nchar(k)); k <- paste0(k,strrep("0",30-nchar(k)))
 part <- function(s) { n <- nchar(s); c(as.numeric(substr(s,1,n-15)),as.numeric(substr(s,n-14,n))) }
 far <- function(y) { s <- strsplit(sprintf("%.29e",y),"e")[[1]]; o <- as.numeric(s[2])-e; s <- sub(".","",s[1],fixed=TRUE); if(abs(o)>1) return(Inf); z <- part(if(o<0) paste0("0",substr(s,1,29)) else if(o>0) paste0(s,"0") else s)-part(k); abs(z[1]*1e15+z[2]) }
 step <- 2^max(floor(log2(abs(x)))-52,-1074); y <- abs(x)+c(0,-step,step); o <- vapply(y,far,0); i <- order(o)
 y <- if(is.finite(o[i[2]])&&o[i[2]]-o[i[1]]<.01*(o[i[1]]+o[i[2]])) halfway(sort(y[i[1:2]]),k,e) else y[i[1]]; if(x<0) -y else y
}
short <- function(x) { if(!is.finite(x)) stop("nonfinite"); for(d in 15:17) { t <- sprintf(paste0("%.",d,"g"),x); if(as.numeric(t)==x) break }; if(!grepl("[.e]",t)) t <- paste0(t,".0"); t }
show_ <- function(x) {
 if(is.null(x)) return("null")
 if(inherits(x,"int")) return(sprintf("%.0f",unclass(x)+0))
 if(is.list(x)) { nm <- names(x); x <- unclass(x); v <- vapply(x,show_,"")
  if(is.null(nm)) return(paste0("[",paste(v,collapse=","),"]"))
  if(!length(v)) return("{}")
  return(paste0("{",paste0(vapply(nm,quote_,""),":",v,collapse=","),"}")) }
 if(length(x)!=1||is.na(x)) stop("untyped output")
 if(is.logical(x)) return(if(x) "true" else "false")
 if(is.character(x)) return(quote_(x))
 short(x)
}
serve <- function(f) {
 con <- file("stdin","rb"); out <- character()
 raw <- readLines(con,encoding="UTF-8",warn=FALSE); close(con)
 for(line in raw) out <- c(out,tryCatch({ q <- parse_json(line); paste0("{\"s\":\"ok\",\"v\":",show_(f(q[[1]],q[[2]])),"}") },
  reject=function(e) "{\"s\":\"reject\"}",
  error=function(e) paste0("{\"s\":\"error\",\"e\":",quote_(paste0(class(e)[1],": ",conditionMessage(e))),"}")))
 writeLines(enc2utf8(out),stdout(),useBytes=TRUE)
}
