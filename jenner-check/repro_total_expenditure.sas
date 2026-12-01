/* Simulated rows with the variable names of project1_v6.sas (8 countries, 2008-2013).
   Total_expenditure is blank for some rows, and for every row of one country,
   as it is in Life Expectancy Data.xlsx. */
data extractData;
	length country $ 8;
	do c = 1 to 8;
		country = cats('Country', c);
		do year = 2008 to 2013;
			Life_expectancy = 60 + c*2 + (year - 2008)*0.4;
			Total_expenditure = 3 + c*0.5 + (year - 2008)*0.1;
			if c = 3 and year in (2009, 2011) then Total_expenditure = .;
			if c = 5 then Total_expenditure = .;
			if c = 7 and year = 2013 then Total_expenditure = .;
			output;
		end;
	end;
	drop c;
run;

proc means data=extractData n mean std;
	class country;
	output out=temp(drop=_type_ _freq_) mean=std= /autoname;
run;

proc standard data=temp replace out=Mean_Std;
run;

proc sort data=extractData out=sortE;
	by country;
run;

proc sort data=Mean_Std out=sortM;
	by country;
run;

/* As written in project1_v6.sas */
data noMissing_asWritten;
	merge sortE sortM;
	by country;
	if Life_expectancy=. then
		Life_expectancy=Life_expectancy_mean;
	if Total_expenditure=. then
		Total_expenditure=Total_expenditure;
	if country ne '';
	keep country year Life_expectancy Total_expenditure;
run;

/* With the country mean on the right-hand side */
data noMissing_fixed;
	merge sortE sortM;
	by country;
	if Life_expectancy=. then
		Life_expectancy=Life_expectancy_mean;
	if Total_expenditure=. then
		Total_expenditure=Total_expenditure_mean;
	if country ne '';
	keep country year Life_expectancy Total_expenditure;
run;

proc means data=noMissing_asWritten n nmiss mean;
	var Total_expenditure;
	title 'As written';
run;

proc means data=noMissing_fixed n nmiss mean;
	var Total_expenditure;
	title 'With Total_expenditure_mean';
run;
