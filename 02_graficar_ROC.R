library(ggplot2)
library(patchwork)
out <- 'reproduccion_ROC'
metrics <- read.csv(file.path(out,'ROC_verificacion_AUC.csv'))
stopifnot(all(abs(metrics$difference)<1e-12))
plots <- list()
for(s in c('talpoida','benedicti')) {
 d <- read.csv(file.path(out,paste0('ROC_curvas_',s,'.csv')))
 m <- metrics[metrics$species==s,]
 labs <- sprintf('P%s: AUC = %.4f',m$fold,m$auc)
 d$particion <- factor(d$fold,levels=m$fold,labels=labs)
 # Las curvas 1, 3 y 4 de benedicti son id\u00e9nticas; se conserva cada registro.
 p <- ggplot(d,aes(fpr,tpr,color=particion)) + geom_path(linewidth=0.65,alpha=0.9) +
 geom_abline(slope=1,intercept=0,linetype=2,color='grey45',linewidth=0.4)+
 coord_equal(xlim=c(0,1),ylim=c(0,1),expand=FALSE)+
 scale_x_continuous(breaks=seq(0,1,.25))+scale_y_continuous(breaks=seq(0,1,.25))+
 labs(title=paste0('E. ',s),subtitle=sprintf('AUC medio de validaci\u00f3n = %.4f',mean(m$auc)),x='Fracci\u00f3n del fondo clasificada como presencia',y='Sensibilidad',color=NULL)+
 theme_classic(base_size=12)+theme(legend.position='bottom',legend.text=element_text(size=9),plot.title=element_text(face='italic'),axis.title.x=element_text(size=9),plot.margin=margin(10,10,10,10))+guides(color=guide_legend(ncol=2))
 plots[[s]] <- p
}
ggsave(file.path(out,'Figura_A1_ROC.png'),plots[[1]]+plots[[2]],width=11,height=5.8,dpi=300,bg='white')
