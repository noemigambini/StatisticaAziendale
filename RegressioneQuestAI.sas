libname progetto '/home/u64180223';
run;


/* Controllo la correlazione tra le variabili quantitative */
proc corr data=progetto.questai;
     var ore_settimana anni genere studente studente_lavoratore lavoratore 
     						chatGPT scopo_studio scopo_riassunto scopo_comprensione
     						scopo_esercizi scopo_lavoro scopo_ricerca;
run;	

proc gplot data=progetto.questai;
     plot ore_settimana * (anni genere studente studente_lavoratore lavoratore 
     						chatGPT scopo_studio scopo_riassunto scopo_comprensione
     						scopo_esercizi scopo_lavoro scopo_ricerca);
run;


data progetto.questai1;
    set progetto.questai;
    
    if quota_abbonamento = . then quota_abbonamento = 0;
run;


/* Stimo il modello di regressione lineare multipla */
proc reg data=progetto.questai1;
     model ore_settimana = anni genere studente studente_lavoratore scopo_studio scopo_riassunto scopo_comprensione
     						scopo_esercizi scopo_lavoro scopo_ricerca abbonamento quota_abbonamento /
     
     selection=stepwise vif;
	 plot r.*p.;
	 plot r.*npp.;
     output out=resid r=e p=yhat;
run;

proc univariate data=resid;
     histogram;
	 var e;
run;

/* Trasformo la y e x*/
data questai_log;
	set progetto.questai1;
	l_ore_settimana = log(ore_settimana);
	l_anni = log(anni);
	l_quota_abbonamento = log(quota_abbonamento);
	if quota_abbonamento=0 then l_quota_abbonamento=0;
run;

proc reg data = questai_log;
	model l_ore_settimana = anni genere studente studente_lavoratore scopo_studio scopo_riassunto scopo_comprensione
	     						scopo_esercizi scopo_lavoro scopo_ricerca abbonamento quota_abbonamento /
	selection=stepwise vif;
	plot r.*p.;
	plot r.*npp.;
    output out=resid r=e p=yhat;
run;     

proc univariate data=resid;
    histogram;
	var e;
run;
					
					
/*
proc reg data = questai_log;
	model l_ore_settimana = l_anni genere studente studente_lavoratore scopo_studio scopo_riassunto scopo_comprensione
	     						scopo_esercizi scopo_lavoro scopo_ricerca abbonamento l_quota_abbonamento;
	selection=stepwise vif;
	plot r.*p.;
	plot r.*npp.;
    output out=resid r=e p=yhat;
run;     

proc univariate data=resid;
    histogram;
	var e;
run;
*/