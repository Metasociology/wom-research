five <- function(v) count_(v,5)
forward <- function(x) {
 arity_(x,3); view <- str_(x[[2]]); other <- str_(x[[3]]); need(view!=other); r <- keyed(x[[1]],4); w <- strs(r,2); a <- nums(r,3,five); b <- opts(r,4,five); k <- !is.na(b)&w%in%c(view,other)
 c(compare(a[k],as.numeric(w[k]!=view),b[k]),list(missing=int(sum(is.na(b)))))
}
reverse <- function(x) {
 arity_(x,2); view <- str_(x[[2]]); r <- keyed(x[[1]],4); w <- strs(r,2); a <- nums(r,3,five); z <- as.character(unlist(lapply(r,function(v) if(is.null(v[[4]])) NA_character_ else str_(v[[4]])))); k <- !is.na(z)
 c(compare(w[k],as.numeric(a[k]==0),as.numeric(z[k]==view)),list(missing=int(sum(!k))))
}
# Table 1, printed page 1606, in thousandths, and whether p < .05 against the community response.
views <- c("community","expressive","utilitarian","theistic")
rate <- rbind(substances=c(0,129,80,-211),trouble=c(0,203,77,-226),volunteering=c(0,-305,-303,27)); mark <- rbind(substances=c(NA,TRUE,FALSE,TRUE),trouble=c(NA,TRUE,FALSE,TRUE),volunteering=c(NA,TRUE,TRUE,FALSE))
published <- function(x) {
 arity_(x,3); o <- match(str_(x[[1]]),rownames(rate)); v <- match(str_(x[[2]]),views); w <- match(str_(x[[3]]),views); need(!is.na(o)&&!is.na(v)&&!is.na(w)&&v!=w); list(ratio=exp((rate[o,v]-rate[o,w])/1000),differs=if(v==1) mark[o,w] else if(w==1) mark[o,v])
}
# Table 2, printed page 1610, in thousandths, with the asterisks of each response and of the joint test.
wave2 <- read.table(text="expressivist|1106|***|876|***|25||***
utilitarian|534|**|848|***|205||**
theistic|553|**|733|**|1242|***|***
moral relativist|225||-120||-391|**|***
friends using substances|-9||-81||15||
friends in trouble|-6||-172||-67||
friends volunteering|49||-20||82||
friends of the same religion|18||-40||58||
adult network closure|-162|**|-168|*|61||**
dating|35||34||-150||
number of friends|177||270|*|-28||",sep="|",quote="",comment.char="",colClasses=c("character",rep(c("numeric","character"),3),"character"),na.strings=character())
second <- function(x) { i <- match(str_(arity_(x,1)[[1]]),wave2[[1]]); need(!is.na(i)); pair <- function(k) list(wave2[i,k]/1000,wave2[i,k+1]); list(expressive=pair(2),utilitarian=pair(4),theistic=pair(6),joint=wave2[i,8]) }
rules <- list(R13.forward=forward,R13.reverse=reverse,R13.published=published,R13.second=second)
rule <- function(id,x) rules[[substring(id,3)]](x)
