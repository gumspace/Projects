library(fpp3)
temp=readr::read_csv("liquor_sales.csv")
View(temp)

Liquor=temp%>%mutate(Date=yearmonth(mdy(Date)))%>%
  as_tsibble(index=Date)

LiquorTRAIN=Liquor%>%filter_index("Jan 1992"~"Feb 2026")

LiquorTRAIN%>%autoplot(Sales)
lambda_sales=LiquorTRAIN%>%features(Sales,guerrero)%>%
  pull(lambda_guerrero)
lambda_sales

LiquorTRAIN=LiquorTRAIN%>%mutate(transform=
                                   box_cox(Sales,lambda_sales))

LiquorTRAIN%>%features(transform,unitroot_ndiffs)

LiquorTRAIN%>%features(transform,unitroot_nsdiffs)


LiquorTRAIN%>%gg_tsdisplay(difference(transform,12)%>%difference(),
                           lag_max=60,plot_type="partial")
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(0,1,1)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(0,1,2)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(1,1,1)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(1,1,2)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(1,1,2)+PDQ(0,1,1)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(0,1,2)+PDQ(0,1,1)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,0)+PDQ(2,1,1)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,0)+PDQ(1,1,1)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,0)+PDQ(3,1,1)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,0)+PDQ(3,1,2)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(3,1,3)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,0)+PDQ(3,1,3)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(0,1,2)+PDQ(3,1,3)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(1,1,2)+PDQ(3,1,3)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(3,1,5)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(3,1,4)))%>%report()
LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,0)+PDQ(2,1,3)))%>%report



modelPRELIM1=LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(0,1,2)))%>%report()
modelPRELIM2=LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,1)+PDQ(3,1,3)))%>%report()
modelPRELIM3=LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,0)+PDQ(3,1,3)))
modelPRELIM4=LiquorTRAIN%>%model(ARIMA(transform~0+pdq(0,1,2)+PDQ(3,1,3)))
modelPROF=LiquorTRAIN%>%model(ARIMA(transform~0+pdq(2,1,0)+PDQ(2,1,3)))

gg_tsdisplay(residuals(modelPRELIM1),lag_max=60,plot_type="partial")
gg_tsdisplay(residuals(modelPRELIM2),lag_max=60,plot_type="partial")
gg_tsdisplay(residuals(modelPRELIM3),lag_max=60,plot_type="partial")
gg_tsdisplay(residuals(modelPRELIM4),lag_max=60,plot_type="partial")
gg_tsdisplay(residuals(modelPROF),lag_max=60,plot_type="partial")

modelFINAL=LiquorTRAIN%>%model(ARIMA(box_cox(Sales,lambda_sales)~0+pdq(2,1,0)+PDQ(2,1,3)))
                
gg_tsdisplay(residuals(modelFINAL),lag_max=60,plot_type="partial")

modelFINAL %>%augment() %>%features(.innov, ljung_box, lag = 60, dof = 7)

modelFINAL=LiquorTRAIN%>%model(MAM=ETS(Sales~error("M")+trend("A")+season("M")),
                               MAdM=ETS(Sales~error("M")+trend("Ad")+season("M")),
                               AAA=ETS(Sales~error("A")+trend("A")+season("A")),
                               SARIMA=ARIMA(box_cox(Sales,lambda_sales)~0+pdq(2,1,0)+PDQ(2,1,3)))

modelFINAL%>%forecast(h=6)%>%autoplot(Liquor%>%filter_index("2025 Jan"~"2026 Aug"),level=95)

model_SUPERFINAL=Liquor%>%model(SARIMA=ARIMA(box_cox(Sales,lambda_sales)~0+pdq(2,1,0)+PDQ(2,1,3)))
model_SUPERFINAL%>%forecast(h=12)%>%autoplot(Liquor%>%filter_index("2025 Jan"~"2027 July"),level=NULL)+
  labs(title="Liquor Sales Forecast for September 2026 - August 2027")



fc=model_SUPERFINAL%>%forecast(h=12)

ggplot()+
  geom_line(data=Liquor%>%filter_index("2025 Jan"~"2027 July"),aes(x=Date,y=Sales,colour="Actual"),linewidth=0.7)+
  geom_line(data=fc,aes(x=Date,y=.mean,colour="Forecast"),linewidth=0.7)+
  scale_colour_manual(values=c("Actual"="black","Forecast"="#2E75B6"))+
  labs(title="Retail Sales Forecast September 2026 - August 2027",x="Date",y="Sales",colour=NULL,caption="Source: Monthly retail sales data")+
  scale_y_continuous(labels=scales::comma)+
  theme_minimal(base_size=14)+
  theme(plot.title=element_text(hjust=0.5,face="bold",size=18),
        plot.caption=element_text(color="grey40",size=10),
        panel.grid.minor=element_blank(),
        panel.grid.major.x=element_blank(),
        legend.position="top",
        axis.title.y=element_text(color="grey30"))

