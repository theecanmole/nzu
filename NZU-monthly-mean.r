## NZU-monthly-mean  R code

# R code to create a mean monthly time series vector of spot prices of the New Zealand Emission Unit (NZU) from raw data of irregular prices webscraped from various web sources.

# Don't forget to do a find and replace of "-" with "/" in nzu-edited-raw-prices-data.csv 

# in an xterminal run "python api.py" to webscrape the NZU prices and save to the csv file "nzu-edited-raw-prices-data.csv"

# check the local folder
getwd()
#setwd("/home/user/R/nzu/nzu")
# or setwd("xxx")

# download raw prices from Github
# urlrawdata <- c("https://raw.githubsimoncontent.com/theecanmole/nzu/master/NZU-weekly-prices-data.csv")
# download.file(urlrawdata, data)

# or read in raw prices data from a local folder specifying header status as false
data <- read.csv("nzu-edited-raw-prices-data.csv",header=FALSE,stringsAsFactors = FALSE)
dim(data)
[1] 2337    5
# examine dataframe
str(data)
'data.frame':	2337 obs. of  5 variables:
 $ V1: chr  "2010/05/14" "2010/05/21" "2010/05/29" "2010/06/11" ...
 $ V2: chr  "17.75" "17.5" "17.5" "17" ...
 $ V3: chr  "http://www.carbonnews.co.nz/story.asp?storyID=4529" "http://www.carbonnews.co.nz/story.asp?storyID=4540" "http://www.carbonnews.co.nz/story.asp?storyID=4540" "http://www.carbonnews.co.nz/story.asp?storyID=4588" ...
 $ V4: chr  "2010/05" "2010/05" "2010/05" "2010/06" ...
 $ V5: chr  "2010/W19" "2010/W20" "2010/W21" "2010/W23" ...

tail(data,2)

# add column names as a character string of the last row
colnames(data) <- as.character(tail(data,1))

colnames(data) 
[1] "date"      "price"     "reference" "month"     "week"  
# delete last row - the old header names
data <- data[-nrow(data),] 

# change formats of date column and price column
data$date <- as.Date(data$date)
data$price <- as.numeric(data$price)

# add month variable/factor to data
data$month <- as.factor(format(data$date, "%Y-%m"))

# load package aweek
library(aweek)

# make aweek vector from date format column and overwrite contents of week column with week start set at Day 1 - Monday (default) 
data$week <- as.aweek(data$date)
# make aweek vector into factor
# data$weekfactor <- factor_aweek(data$week)

# examine the dataframe again to check formats of columns
str(data)
'data.frame':	2336 obs. of  5 variables:
 $ date     : Date, format: "2010-05-14" "2010-05-21" ...
 $ price    : num  17.8 17.5 17.5 17 17.8 ...
 $ reference: chr  "http://www.carbonnews.co.nz/story.asp?storyID=4529" "http://www.carbonnews.co.nz/story.asp?storyID=4540" "http://www.carbonnews.co.nz/story.asp?storyID=4540" "http://www.carbonnews.co.nz/story.asp?storyID=4588" ...
 $ month    : Factor w/ 199 levels "2010-05","2010-06",..: 1 1 1 2 2 2 3 3 4 4 ...
 $ week     : 'aweek' chr  "2010-W19-5" "2010-W20-5" "2010-W21-6" "2010-W23-5" ...
  ..- attr(*, "week_start")= int 1
  
# create new dataframe of monthly mean prices 
monthprice <- aggregate(price ~ month, data, mean) 

# replace month factor with mid-month 15th of month date-formatted object 
monthprice[["month"]] = seq(as.Date('2010-05-15'), by = 'months', length = nrow(monthprice)) 
# rename columns
colnames(monthprice) <- c("date","price")
# round mean prices to whole cents
monthprice[["price"]] = round(monthprice[["price"]], digits = 2)

# examine the monthly price dataframe
str(monthprice)
'data.frame':	199 obs. of  2 variables:
 $ date : Date, format: "2010-05-15" "2010-06-15" ...
 $ price: num  17.6 17.4 18.1 18.4 20.1 ...

## weekly time series
str(data$week) 
 'aweek' chr [1:2336] "2010-W19-5" "2010-W20-5" "2010-W21-6" "2010-W23-5" ...
 - attr(*, "week_start")= int 1
  
head(data$week,2) 
<aweek start: Monday>
[1] "2010-W19-5" "2010-W20-5"

# remove week day part from aweek week and stay in aweek format
data$week <- trunc(data$week) 

# create new dataframe of weekly mean price based on 'aweek' variable 
weeklyprice <- aggregate(price ~ week, data, mean)
weeklyprice[["price"]] <- round(weeklyprice[["price"]], digits = 2)
str(weeklyprice) 
'data.frame':	763 obs. of  2 variables:
 $ week : 'aweek' chr  "2010-W19" "2010-W20" "2010-W21" "2010-W23" ...
  ..- attr(*, "week_start")= int 1
 $ price: num  17.8 17.5 17.5 17 17.8 ...

# includes missing data, as levels (all weeks) = 709 but obs (weeks with price) = 615 

tail(weeklyprice)

# add date column from aweek week & change to date format 
weeklyprice[["date"]] <- as.Date(weeklyprice[["week"]])  

# round mean prices to whole cents
weeklyprice[["price"]] = round(weeklyprice[["price"]], digits = 2)

tail(weeklyprice)

# change order of columns
weeklyprice <- weeklyprice[,c(3,2,1)]


## Fill in the missing values in the weekly prices data series - as there are no prices for at least 95 weeks
# check for NAs
summary(weeklyprice$date) 
# none
# How many weeks should be included if there were prices for all weeks?
weeklypriceallDates <- seq.Date( min(weeklyprice$date), max(weeklyprice$date), "week")

str(weeklypriceallDates)
 Date[1:864], format: "2010-05-10" "2010-05-17" "2010-05-24" "2010-05-31" ...

# How many weeks were there in weekly prices dataframe which omits weeks with missing prices?
nrow(weeklyprice)
[1] 763
# How many missing weeks?
length(weeklypriceallDates) - nrow(weeklyprice)
[1] 101
# So 101 missing prices/weeks

# create dataframe of all the weeks with missing weeks of prices as NA
weeklypricemissingprices <- merge(x= data.frame(date = weeklypriceallDates),  y = weeklyprice,  all.x=TRUE)

str(weeklypricemissingprices)
'data.frame':	864 obs. of  3 variables:
 $ date : Date, format: "2010-05-10" "2010-05-17" ...
 $ price: num  17.8 17.5 17.5 NA 17 ...
 $ week : 'aweek' chr  "2010-W19" "2010-W20" "2010-W21" NA ...
  ..- attr(*, "week_start")= int 1

head(weeklypricemissingprices,9)
       date price     week
1 2010-05-10 17.75 2010-W19
2 2010-05-17 17.50 2010-W20
3 2010-05-24 17.50 2010-W21
4 2010-05-31    NA     <NA>
5 2010-06-07 17.00 2010-W23
6 2010-06-14    NA     <NA>
7 2010-06-21 17.75 2010-W25
8 2010-06-28 17.50 2010-W26
9 2010-07-05 18.00 2010-W27

# load package zoo
library("zoo")

# Convert the data frame price and date columns to a zoo time series object
weeklypricemissingpriceszoo <- zoo(weeklypricemissingprices[["price"]], weeklypricemissingprices[["date"]])

str(weeklypricemissingpriceszoo) 
‘zoo’ series from 2010-05-10 to 2026-10-26
  Data: num [1:864] 17.8 17.5 17.5 NA 17 ...
  Index:  Date[1:864], format: "2010-05-10" "2010-05-17" "2010-05-24" "2010-05-31" "2010-06-07" ...
  
head(weeklypricemissingpriceszoo,9)
2010-05-10 2010-05-17 2010-05-24 2010-05-31 2010-06-07 2010-06-14 2010-06-21 
     17.75      17.50      17.50         NA      17.00         NA      17.75 
2010-06-28 2010-07-05 
     17.50      18.00 

# calculate the missing values with zoo na.approx which is linear interpolation to fill in NA values     
# fill in the missing prices with linear interpolation via zoo package and save output  
weeklypricefilled <- na.approx(weeklypricemissingpriceszoo)

head(weeklypricefilled)
2010-05-10 2010-05-17 2010-05-24 2010-05-31 2010-06-07 2010-06-14 
    17.750     17.500     17.500     17.250     17.000     17.375
# check zoo object
str(weeklypricefilled)
‘zoo’ series from 2010-05-10 to 2026-11-23
  Data: num [1:864] 17.8 17.5 17.5 17.2 17 ...
  Index:  Date[1:864], format: "2010-05-10" "2010-05-17" "2010-05-24" "2010-05-31" "2010-06-07" ...

# Convert zoo time series to a data.frame
weeklypricefilleddataframe <- data.frame(date=index(weeklypricefilled),price=coredata(weeklypricefilled))   

# round prices to cents
weeklypricefilleddataframe[["price"]] <- round(weeklypricefilleddataframe[["price"]],2)

summary(weeklypricefilleddataframe[["price"]])

# check dataframe
str(weeklypricefilleddataframe)
'data.frame':	864 obs. of  2 variables:
 $ date : Date, format: "2010-05-10" "2010-05-17" ...
 $ price: num  17.8 17.5 17.5 17.2 17 ...
 
# write the infilled mean price per week dataframe to a .csv file 
write.table(weeklypricefilleddataframe, file = "weeklypricefilled.csv", sep = ",", col.names = TRUE, qmethod = "double",row.names = FALSE)  
-------------------------------------------------------  
# subset out the spot prices only from data 
spotprice <- data[,c(1,2)] 
# write the spot prices dataframe to a .csv file 

write.table(spotprice, file = "spotprices.csv", sep = ",", col.names = TRUE, qmethod = "double",row.names = FALSE) 

# write the edited raw prices and urls to a .csv file 
# write.table(data, file = "nzu-edited-raw-prices-data.csv", sep = ",", col.names = TRUE, qmethod = "double",row.names = FALSE)

# write the mean monthly price dataframe to a .csv file 
write.table(monthprice, file = "nzu-month-price.csv", sep = ",", col.names = TRUE, qmethod = "double",row.names = FALSE)

# write the mean week price dataframe to a .csv file 
write.table(weeklypricefilleddataframe, file = "weeklypricefilled.csv", sep = ",", col.names = TRUE, qmethod = "double",row.names = FALSE)

## fill in missing values in week day spot prices

library("zoo")
#spotprice <- read.csv("spotprices.csv", colClasses = c("Date","numeric"))

str(spotprice) 
'data.frame':	2336 obs. of  2 variables:
 $ date : Date, format: "2010-05-14" "2010-05-21" ...
 $ price: num  17.8 17.5 17.5 17 17.8 ...
# check for missing values
summary(spotprice$date)
 NAs 0

# How many day dates should be included if there were prices for all days from May 2010 to the present?
spotpricealldates <- seq.Date(from=min(spotprice$date), to=max(spotprice$date), by="day")

#spotpricealldates <- seq.Date(spotprice$date[1], spotprice[["date"]][2060], by= "day")

length(spotpricealldates) 
[1] 6040
# how many days with missing values are there?
length(spotpricealldates) - nrow(spotprice) 
[1] 3704

# create dataframe by merge of (x=) all the dates with (y=) only smaller data of dates with prices and with missing prices added as NA
spotpricealldatesmissingprices <- merge(x= data.frame(date = spotpricealldates),  y = spotprice,  all.x=TRUE)

str(spotpricealldatesmissingprices) 
'data.frame':	6040 obs. of  2 variables:
 $ date : Date, format: "2010-05-14" "2010-05-15" ...
 $ price: num  17.8 NA NA NA NA ...

head(spotpricealldatesmissingprices) 
        date price
1 2010-05-14 17.75
2 2010-05-15    NA
3 2010-05-16    NA
4 2010-05-17    NA
5 2010-05-18    NA
6 2010-05-19    NA

# Convert the data frame price and date columns to a zoo time series object
spotpricealldatesmissingpriceszoo <- zoo(spotpricealldatesmissingprices[["price"]], spotpricealldatesmissingprices[["date"]])

# check the object's structure
str(spotpricealldatesmissingpriceszoo)
‘zoo’ series from 2010-05-14 to 2026-10-27
  Data: num [1:6040] 17.8 NA NA NA NA ...
  Index:  Date[1:6040], format: "2010-05-14" "2010-05-15" "2010-05-16" "2010-05-17" "2010-05-18" ...

# look a first 6 lines/rows
head(spotpricealldatesmissingpriceszoo) 
2010-05-14 2010-05-15 2010-05-16 2010-05-17 2010-05-18 2010-05-19 
     17.75         NA         NA         NA         NA         NA

# create a zoo time series matrix with filled in the missing prices with linear interpolation via zoo package and save output  
spotpricefilled <- na.approx(spotpricealldatesmissingpriceszoo)

# round infilled values to cents
spotpricefilled <- round(spotpricefilled,2)

head(spotpricefilled) 
2010-05-14 2010-05-15 2010-05-16 2010-05-17 2010-05-18 2010-05-19 
     17.75      17.71      17.68      17.64      17.61      17.57

str(spotpricefilled) 
‘zoo’ series from 2010-05-14 to 2026-10-30
  Data: num [1:6040] 17.8 17.7 17.7 17.6 17.6 ...
  Index:  Date[1:6040], format: "2010-05-14" "2010-05-15" "2010-05-16" "2010-05-17" "2010-05-18" ...

# Convert  the zoo object to a data frame
spotpricefilleddataframe <- data.frame(date=index(spotpricefilled),price=coredata(spotpricefilled))   

# Get the days of week and add to dataframe
spotpricefilleddataframe$day <- format(as.Date(spotpricefilleddataframe$date), "%A")

head(spotpricefilleddataframe)  
        date price       day
1 2010-05-14 17.75    Friday
2 2010-05-15 17.71  Saturday
3 2010-05-16 17.68    Sunday
4 2010-05-17 17.64    Monday
5 2010-05-18 17.61   Tuesday
6 2010-05-19 17.57 Wednesday 

# Where are the Saturdays ? use Logical indexing
idSat <- spotpricefilleddataframe$day == "Saturday"  
idSat
[1] FALSE FALSE  TRUE FALSE ....

# leave out the Saturdays from the dataframe
spotpricefilleddataframe <- spotpricefilleddataframe[!idSat, ]

# Where are the Sundays ?
idSun <- spotpricefilleddataframe$day == "Sunday"  
idSun
# leave out the Sundays
spotpricefilleddataframe <- spotpricefilleddataframe[!idSun, ] 

dim(spotpricefilleddataframe) 
[1] 4314    3
# read in holidays from qlcal package
library("qlcal")
citation("qlcal")
To cite package ‘qlcal’ in publications use:
  Eddelbuettel D, QuantLib Authors (2025). _qlcal: R Bindings to the
  Calendaring Functionality of 'QuantLib'_. R package version 0.0.17,
  <https://CRAN.R-project.org/package=qlcal>.

# set calendar to New Zealand
setCalendar("NewZealand")

# Get the business days and holidays and add to dateframe
spotpricefilleddataframe$businessday <- isBusinessDay(spotpricefilleddataframe[["date"]])

# check dataframe
str(spotpricefilleddataframe)
'data.frame':	4314 obs. of  4 variables:
 $ date       : Date, format: "2010-05-14" "2010-05-17" ...
 $ price      : num  17.8 17.6 17.6 17.6 17.5 ...
 $ day        : chr  "Friday" "Monday" "Tuesday" "Wednesday" ...
 $ businessday: logi  TRUE TRUE TRUE TRUE TRUE TRUE ...

table(spotpricefilleddataframe$businessday)
FALSE  TRUE
  182  4132

# create logical vector for days that were holidays
idHoliday <- spotpricefilleddataframe$businessday == "FALSE"
table(idHoliday)
idHoliday
FALSE  TRUE
 4132   182
# omit the the holiday dates with the logical vector
spotpricefilleddataframe <- spotpricefilleddataframe[!idHoliday, ]

str(spotpricefilleddataframe)  
'data.frame':	4132 obs. of  4 variables:
 $ date       : Date, format: "2010-05-14" "2010-05-17" ...
 $ price      : num  17.8 17.6 17.6 17.6 17.5 ...
 $ day        : chr  "Friday" "Monday" "Tuesday" "Wednesday" ...
 $ businessday: logi  TRUE TRUE TRUE TRUE TRUE TRUE ...

# first 6 rows
head(spotpricefilleddataframe)
       date price       day
1 2010-05-14 17.75    Friday
4 2010-05-17 17.64    Monday
5 2010-05-18 17.61   Tuesday
6 2010-05-19 17.57 Wednesday
7 2010-05-20 17.54  Thursday
8 2010-05-21 17.50    Friday 
# last 6 rows
tail(spotpricefilleddataframe)


# write the spot prices dataframe to a .csv file 
write.table(spotpricefilleddataframe, file = "spotpricesinfilled.csv", sep = ",", col.names = TRUE, qmethod = "double",row.names = FALSE) 
#spotpricefilleddataframe <- read.csv("spotpricesinfilled.csv", colClasses = c("Date","numeric","character")) 

## create rolling mean time series

# read in the infilled spot prices data if needed
#spotpricefilleddataframe <- read.csv("spotpricesinfilled.csv")
# confirm date format of date column if needed
#spotpricesinfilled[["date"]] <- as.Date(spotpricesinfilled[["date"]]) 

spot <- spotpricefilleddataframe[,1:2]
str(spot) 
'data.frame':	4132 obs. of  2 variables:
 $ date : Date, format: "2010-05-14" "2010-05-17" ...
 $ price: num  17.8 17.6 17.6 17.6 17.5 ...

nrow(spot)

# write the infilled spot prices dataframe to a .csv file 
#write.table(spot, file = "spotpricesinfilled.csv", sep = ",", col.names = TRUE, qmethod = "double",row.names = FALSE)

## Generic functions for computing rolling means, maximums, medians, and sums of ordered observations.

Usage
rollmean(x, k, fill = if (na.pad) NA, na.pad = FALSE, align = c("center", "left", "right"), ...)

# create 21 day (a month of week days) rolling average
spot$spotroll31 <- rollmean(spot[["price"]], k =21,  fill = NA, align = c("center"))

# round the rolling mean values to cents
spot$spotroll31 <- round(spot$spotroll31,2)

# create dataframe of only the 21 day rolling mean values and dates
spotrollmean31  <-spot[,c(1,3)] 
colnames(spotrollmean31) <- c("date","price") 
str(spotrollmean31) 
'data.frame':	4132 obs. of  2 variables:
 $ date : Date, format: "2010-05-14" "2010-05-17" ...
 $ price: num  NA NA NA NA NA NA NA NA NA NA ...

# summarise
   Min. 1st Qu.  Median    Mean 3rd Qu.    Max.    NAs
  1.750   9.492  22.830  30.652  52.127  86.950      20
# ok 10 NAs at end and start
  
# write the spot prices dataframe to a .csv file 
write.table(spotrollmean31, file = "spotrollmean31.csv", sep = ",", col.names = TRUE, qmethod = "double",row.names = FALSE)  

## charts
# read in monthly mean prices data (if needed)
monthprice <- read.csv("nzu-month-price.csv", skip=0, header=TRUE, sep=",", colClasses = c("Date","numeric"),na.strings="NA", dec=".", strip.white=TRUE)
ls()
# make a time series out of mean NZU price per month
# mpts <- ts(data = monthprice[["price"]], start =c(2010, 5), deltat = 1/12) 
# mpzoo <- zoo(x = monthprice[["price"]], order.by= monthprice[["date"]])

# create svg format chart of mean monthly price with 14 pt text font and grid lines via 'grid'
# #B80000				Guardsman Red,  old colour #ED1A3B
# creat label dates sequence and labels
atlabels <- seq.Date( from = as.Date("2010-12-31") , to =as.Date("2026-12-31"),by ="years")
length(atlabels)
[1] 17
ticklabels <- 2010:2026
length(ticklabels)
[1] 17

svg(filename="NZUprice-720by540.svg", width = 8, height = 6, pointsize = 14, onefile = FALSE, family = "sans", bg = "white", antialias = c("default", "none", "gray", "subpixel"))  
par(mar=c(2.7,2.7,1,1)+0.1)
plot(monthprice,axes=FALSE,tck=0.01,ann=TRUE, las=1,col="#B80000",lwd=2,type='l',lty=1)
box()
grid(col="darkgray",lwd=1)
axis(side=1, tcl = 0.25, at = atlabels, labels= ticklabels, tick=TRUE)
axis(side=2, tcl = 0.25,las=2, at = NULL,  labels= NULL, tick=TRUE)
axis(side=4, tck=0.01, las=0,tick=TRUE,labels = FALSE)
mtext(side=1,cex=0.8,line=-1.1,"Data: 'NZU monthly prices' https://github.com/theecanmole/nzu")
mtext(side=3,cex=1.2, line=-2.2,expression(paste("New Zealand Unit monthly mean prices 2010 - 2026")) )
mtext(side=2,cex=1, line=-1.3,"$NZ Dollars/tonne")
mtext(side=4,cex=0.75, line=0.05,R.version.string)
dev.off()

# create svg format chart of all infilled spot (secondary) prices with 14 pt text font and grid lines via 'grid' with colour as 'pomegranite' "#ED1A3B"

svg(filename="NZU-spot-prices-720by540.svg", width = 8, height = 6, pointsize = 14, onefile = FALSE, family = "sans", bg = "white", antialias = c("default", "none", "gray", "subpixel"))  
par(mar=c(2.7,2.7,1,1)+0.1)
plot(spotpricefilleddataframe[["date"]],spotpricefilleddataframe[["price"]],xlab="",ylab="",tck=0.01,ann=TRUE, las=1,col= "#B80000" ,lwd=1,type='l',lty=1)
grid(col="darkgray",lwd=1)
axis(side=4, tck=0.01, las=0,tick=TRUE,labels = FALSE)
mtext(side=1,cex=0.9,line=-1.3,"Data: 'NZU prices' https://github.com/theecanmole/nzu")
mtext(side=3,cex=1.2, line=-2.2,expression(paste("New Zealand Unit spot prices 2010 - 2026")) )
mtext(side=2,cex=1, line=-1.3,"$NZ Dollars/tonne")
mtext(side=4,cex=0.75, line=0.05,R.version.string)
dev.off()

# create svg format chart of all weekly mean spot (secondary) prices with 14 pt text font and grid lines via 'grid' 
# create time series object for average weekly prices
str(weeklypricefilled) 

svg(filename="NZU-mean-weekly-prices-720by540.svg", width = 8, height = 6, pointsize = 14, onefile = FALSE, family = "sans", bg = "white", antialias = c("default", "none", "gray", "subpixel"))  
par(mar=c(2.7,2.7,1,1)+0.1)
plot(weeklypricefilled,xlab="",ylab="",tck=0.01,ann=T, las=1,col="#B80000",lwd=1,type='l',lty=1)
grid(col="darkgray",lwd=1)
axis(side=4, tck=0.01, las=0,tick=TRUE,labels = FALSE)
mtext(side=1,cex=0.8,line=-1.1,"Data: 'NZU monthly prices' https://github.com/theecanmole/nzu")
mtext(side=3,cex=1.2, line=-2.2,expression(paste("New Zealand Unit mean weekly spot prices 2010 2026")) )
mtext(side=2,cex=1, line=-1.3,"$NZ Dollars/tonne")
mtext(side=4,cex=0.75, line=0.05,R.version.string)
dev.off()

# 	colour 		Jelly Bean blue  "#2D74B5"
# create svg format chart of 21 day rolling mean of infilled spot prices 
svg(filename="NZU-rollingmean-prices-720by540.svg", width = 8, height = 6, pointsize = 14, onefile = FALSE, family = "sans", bg = "white", antialias = c("default", "none", "gray", "subpixel"))  
par(mar=c(2.7,2.7,1,1)+0.1)
plot(spotrollmean31,xlab="",ylab="",tck=0.01,ann=T, las=1,col="#2D74B5",lwd=2,type='l',lty=1)
grid(col="darkgray",lwd=1)
axis(side=4, tck=0.01, las=0,tick=TRUE,labels = FALSE)
mtext(side=1,cex=0.8,line=-1.1,"Data: 'NZU prices' https://github.com/theecanmole/nzu")
mtext(side=3,cex=1.2, line=-2.2,expression(paste("New Zealand Unit 21 day rolling mean spot prices 2010 2026")) )
mtext(side=2,cex=1, line=-1.3,"$NZ Dollars/tonne")
mtext(side=4,cex=0.75, line=0.05,R.version.string)
dev.off()

## Session information
sessionInfo()
R version 4.5.3 (2026-03-11)
Platform: x86_64-pc-linux-gnu
Running under: Debian GNU/Linux 13 (trixie)

Matrix products: default
BLAS:   /usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3
LAPACK: /usr/lib/x86_64-linux-gnu/openblas-pthread/liblapack.so.3;  LAPACK version 3.12.0

locale:
 [1] LC_CTYPE=en_NZ.UTF-8          LC_NUMERIC=C
 [3] LC_TIME=en_NZ.UTF-8           LC_COLLATE=en_NZ.UTF-8
 [5] LC_MONETARY=en_NZ.UTF-8       LC_MESSAGES=en_NZ.UTF-8
 [7] LC_PAPER=en_NZ.UTF-8          LC_NAME=en_NZ.UTF-8
 [9] LC_ADDRESS=en_NZ.UTF-8        LC_TELEPHONE=en_NZ.UTF-8
[11] LC_MEASUREMENT=en_NZ.UTF-8    LC_IDENTIFICATION=en_NZ.UTF-8

time zone: Pacific/Auckland
tzcode source: system (glibc)

attached base packages:
[1] stats     graphics  grDevices utils     datasets  methods   base

other attached packages:
[1] qlcal_0.1.1  zoo_1.8-15   aweek_1.0.3  rkward_0.8.0

loaded via a namespace (and not attached):
[1] compiler_4.5.3 tools_4.5.3    Rcpp_1.1.2     grid_4.5.3     lattice_0.22-9
# to 9/07/2026
sessionInfo()
R version 4.2.2 Patched (2022-11-10 r83330)
Platform: x86_64-pc-linux-gnu (64-bit)
Running under: Debian GNU/Linux 12 (bookworm)

Matrix products: default
BLAS:   /usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3
LAPACK: /usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.21.so

locale:
 [1] LC_CTYPE=en_NZ.UTF-8          LC_NUMERIC=C
 [3] LC_TIME=en_NZ.UTF-8           LC_COLLATE=en_NZ.UTF-8
 [5] LC_MONETARY=en_NZ.UTF-8       LC_MESSAGES=en_NZ.UTF-8
 [7] LC_PAPER=en_NZ.UTF-8          LC_NAME=en_NZ.UTF-8
 [9] LC_ADDRESS=en_NZ.UTF-8        LC_TELEPHONE=en_NZ.UTF-8
[11] LC_MEASUREMENT=en_NZ.UTF-8    LC_IDENTIFICATION=en_NZ.UTF-8

attached base packages:
[1] stats     graphics  grDevices utils     datasets  methods   base

other attached packages:
[1] qlcal_0.0.17 zoo_1.8-15   aweek_1.0.3  rkward_0.7.5

loaded via a namespace (and not attached):
[1] compiler_4.2.2 tools_4.2.2    Rcpp_1.1.1     grid_4.2.2     lattice_0.22-7

# from 24/12/2025
sessionInfo()
R version 4.4.2 (2024-10-31)
Platform: x86_64-pc-linux-gnu
Running under: Debian GNU/Linux 12 (bookworm)

Matrix products: default
BLAS:   /usr/lib/x86_64-linux-gnu/openblas-pthread/libblas.so.3
LAPACK: /usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.21.so;  LAPACK version 3.11.0

locale:
 [1] LC_CTYPE=en_NZ.UTF-8          LC_NUMERIC=C
 [3] LC_TIME=en_NZ.UTF-8           LC_COLLATE=en_NZ.UTF-8
 [5] LC_MONETARY=en_NZ.UTF-8       LC_MESSAGES=en_NZ.UTF-8
 [7] LC_PAPER=en_NZ.UTF-8          LC_NAME=en_NZ.UTF-8
 [9] LC_ADDRESS=en_NZ.UTF-8        LC_TELEPHONE=en_NZ.UTF-8
[11] LC_MEASUREMENT=en_NZ.UTF-8    LC_IDENTIFICATION=en_NZ.UTF-8

time zone: Pacific/Auckland
tzcode source: system (glibc)

attached base packages:
[1] stats     graphics  grDevices utils     datasets  methods   base

other attached packages:
[1] qlcal_0.0.17 zoo_1.8-12   aweek_1.0.3  rkward_0.7.5

loaded via a namespace (and not attached):
[1] compiler_4.4.2 tools_4.4.2    Rcpp_1.0.14    grid_4.4.2     lattice_0.22-6
# to 23/12/2025
sessionInfo()
R version 3.5.2 (2018-12-20)
Platform: i686-pc-linux-gnu (32-bit)
Running under: Debian GNU/Linux 9 (stretch)

Matrix products: default
BLAS: /usr/lib/libblas/libblas.so.3.7.0
LAPACK: /usr/lib/lapack/liblapack.so.3.7.0

locale:
 [1] LC_CTYPE=en_NZ.UTF-8          LC_NUMERIC=C                 
 [3] LC_TIME=en_NZ.UTF-8           LC_COLLATE=en_NZ.UTF-8       
 [5] LC_MONETARY=en_NZ.UTF-8       LC_MESSAGES=en_NZ.UTF-8      
 [7] LC_PAPER=en_NZ.UTF-8          LC_NAME=en_NZ.UTF-8          
 [9] LC_ADDRESS=en_NZ.UTF-8        LC_TELEPHONE=en_NZ.UTF-8     
[11] LC_MEASUREMENT=en_NZ.UTF-8    LC_IDENTIFICATION=en_NZ.UTF-8

attached base packages:
[1] stats     graphics  grDevices utils     datasets  methods   base     

other attached packages:
[1] zoo_1.8-14   aweek_1.0.3  rkward_0.7.0

loaded via a namespace (and not attached):
[1] compiler_3.5.2  tools_3.5.2     grid_3.5.2      lattice_0.20-38
