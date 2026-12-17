library(readxl)
library(plm)
library(lmtest)
library(sandwich)
library(ggplot2)

df=read_excel("capstone_48_states.xlsx", sheet="Data")
df=as.data.frame(df) 
df$date=as.Date(df$date)
View(df)

pand = subset(df,df$date>=as.Date("2020-03-01")&df$date<=
                as.Date("2022-12-01"))
avg_s = aggregate(stringency~state,data=pand,FUN=mean)

names(avg_s)=c("state","avg_stringency")
df=merge(df,avg_s,by="state")
View(df)

df$strict=ifelse(df$avg_stringency>median(df$avg_stringency),1,0)

table(df$strict[df$date==as.Date("2020-01-01")]) 

median(df$avg_stringency)

df$during=ifelse(df$date>=as.Date("2020-03-01")&df$date<=as.Date("2022-12-01"),1,0)

df$post=ifelse(df$date>=as.Date("2023-01-01"),1,0)

df$after=ifelse(df$date>=as.Date("2020-03-01"),1,0)

df$strict_after=df$strict*df$after

df$strict_during=df$strict*df$during

df$strict_post=df$strict*df$post

df$t=as.numeric(factor(df$date))

m_strict_before=mean(df$ln_jobs[df$strict==1&df$after==0])

m_strict_after=mean(df$ln_jobs[df$strict==1&df$after==1])

m_less_before=mean(df$ln_jobs[df$strict==0&df$after==0])

m_less_after=mean(df$ln_jobs[df$strict==0&df$after==1])

change_strict=m_strict_after-m_strict_before
change_strict

change_less=m_less_after-m_less_before
change_less

change_strict-change_less

model1=lm(ln_jobs~strict_after+state+t,data=df)
summary(model1)

model2=lm(ln_jobs~strict_after+state+factor(date),data=df)
summary(model2)

model3=lm(ln_jobs~strict_during+strict_post+state+factor(date),data=df)
summary(model3)

model4=lm(ln_jobs~strict_after+state+factor(date)+t,data=df)
summary(model4)

model5=lm(ln_jobs~strict_during+strict_post+state+factor(date)+t,data=df)
summary(model5)

model6=lm(ln_jobs~strict_during+strict_post+state+t,data=df)
summary(model6)

coeftest(model1,vcov=vcovCL(model1,cluster=~state))
coeftest(model2,vcov=vcovCL(model2,cluster=~state))
coeftest(model3,vcov=vcovCL(model3,cluster=~state))
coeftest(model4,vcov=vcovCL(model4,cluster=~state))
coeftest(model5,vcov=vcovCL(model5,cluster=~state))

bptest(model1)
bptest(model2)
bptest(model3)
bptest(model4)
bptest(model5)
bptest(model6)

resettest(model1)
resettest(model2)
resettest(model3)
resettest(model4)
resettest(model5)
resettest(model6)

anova(model1,model2,model3)

sum(df$covdeaths[df$strict==1&df$during==1],na.rm=TRUE)
sum(df$covdeaths[df$strict==0&df$during==1],na.rm=TRUE)

mean(df$jobs[df$strict == 1 & df$date == as.Date("2020-02-01")]) * 0.0240

avg_s$group = ifelse(avg_s$avg_stringency > median(avg_s$avg_stringency), "Stricter states", "Less strict states")

ggplot(avg_s, aes(x = reorder(state, avg_stringency), y = avg_stringency, fill = group)) +
  geom_col() +
  geom_hline(yintercept = median(avg_s$avg_stringency), linetype = "dashed") +
  labs(title = "Average stringency, Mar 2020 to Dec 2022, split at the median",
       x = "", y = "Average stringency (0 to 100)", fill = "") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 90, size = 7))

feb = subset(df, df$date == as.Date("2020-02-01"))[, c("state", "jobs")]
names(feb) = c("state", "jobs_feb2020")
df = merge(df, feb, by = "state")
df$jobs_index = df$jobs / df$jobs_feb2020 * 100

grp = aggregate(jobs_index ~ date + strict, data = df, FUN = mean)
grp$group = ifelse(grp$strict == 1, "Stricter states", "Less strict states")

ggplot(grp, aes(x = date, y = jobs_index, color = group)) +
  geom_line(linewidth = 1) +
  geom_hline(yintercept = 100, linetype = "dashed") +
  annotate("rect", xmin = as.Date("2020-03-01"), xmax = as.Date("2022-12-01"),
           ymin = -Inf, ymax = Inf, alpha = 0.1) +
  labs(title = "Jobs index (Feb 2020 = 100), stricter vs. less strict states",
       x = "", y = "Jobs index", color = "") +
  theme_minimal()

back = subset(grp, grp$date > as.Date("2020-02-01") & grp$jobs_index >= 100)
aggregate(date ~ group, data = back, FUN = min)

df$deaths_100k=df$covdeaths/df$pop*100
df$ln_pop=log(df$pop)

summary(df$jobs)
sd(df$jobs)
summary(df$strict_after)
sd(df$strict_after)
summary(pand$stringency)
sd(pand$stringency)
summary(avg_s$avg_stringency)
sd(avg_s$avg_stringency)
summary(df$deaths_100k)
sd(df$deaths_100k,na.rm=TRUE)
summary(df$pop)
sd(df$pop)

model1c=lm(ln_jobs~strict_after+deaths_100k+state+t,data=df)
summary(model1c)
model2c=lm(ln_jobs~strict_after+deaths_100k+state+factor(date),data=df)
summary(model2c)
model3c=lm(ln_jobs~strict_during+strict_post+deaths_100k+state+factor(date),data=df)
summary(model3c)

model2p=lm(ln_jobs~strict_after+deaths_100k+ln_pop+state+factor(date),data=df)
summary(model2p)
model3p=lm(ln_jobs~strict_during+strict_post+deaths_100k+ln_pop+state+factor(date),data=df)
summary(model3p)

coeftest(model1c,vcov=vcovCL(model1c,cluster=~state))
coeftest(model2c,vcov=vcovCL(model2c,cluster=~state))
coeftest(model3c,vcov=vcovCL(model3c,cluster=~state))
coeftest(model2p,vcov=vcovCL(model2p,cluster=~state))
coeftest(model3p,vcov=vcovCL(model3p,cluster=~state))

summary(model1c)$adj.r.squared; nobs(model1c)
summary(model2c)$adj.r.squared; nobs(model2c)
summary(model3c)$adj.r.squared; nobs(model3c)
summary(model2p)$adj.r.squared; nobs(model2p)
summary(model3p)$adj.r.squared; nobs(model3p)

bptest(model1c)
bptest(model2c)
bptest(model3c)
resettest(model1c)
resettest(model2c)
resettest(model3c)
anova(model1c,model2c)

avg_s$rank=rank(avg_s$avg_stringency)
top10=avg_s$state[avg_s$rank>=39]
bottom10=avg_s$state[avg_s$rank<=10]
top10
bottom10
df10=subset(df,df$state %in% c(top10,bottom10))
df10$strict10=ifelse(df10$state %in% top10,1,0)
df10$strict10_after=df10$strict10*df10$after
rob1=lm(ln_jobs~strict10_after+deaths_100k+state+factor(date),data=df10)
rob1p=lm(ln_jobs~strict10_after+deaths_100k+ln_pop+state+factor(date),data=df10)
coeftest(rob1,vcov=vcovCL(rob1,cluster=~state))["strict10_after",]
coeftest(rob1p,vcov=vcovCL(rob1p,cluster=~state))["strict10_after",]

df22=subset(df,df$date<=as.Date("2022-12-01"))
rob2=lm(ln_jobs~stringency+deaths_100k+state+factor(date),data=df22)
rob2p=lm(ln_jobs~stringency+deaths_100k+ln_pop+state+factor(date),data=df22)
coeftest(rob2,vcov=vcovCL(rob2,cluster=~state))["stringency",]
coeftest(rob2p,vcov=vcovCL(rob2p,cluster=~state))["stringency",]

mean(df$jobs[df$strict == 1 & df$date == as.Date("2020-02-01")]) * 0.0239
sum(df$jobs[df$strict == 1 & df$date == as.Date("2020-02-01")]) * 0.0239

pop15=df[df$date==as.Date("2015-01-01"),c("state","strict","pop")]
pop19=df[df$date==as.Date("2019-01-01"),c("state","pop")]
pop20=df[df$date==as.Date("2020-01-01"),c("state","pop")]
pop25=df[df$date==as.Date("2025-01-01"),c("state","pop")]
names(pop19)[2]="pop19"; names(pop20)[2]="pop20"; names(pop25)[2]="pop25"
popg=merge(merge(merge(pop15,pop19,by="state"),pop20,by="state"),pop25,by="state")
popg$growth15_19=(popg$pop19/popg$pop-1)*100
popg$growth20_25=(popg$pop25/popg$pop20-1)*100
aggregate(cbind(growth15_19,growth20_25)~strict,data=popg,FUN=mean)

