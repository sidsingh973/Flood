clc;
clear all
close all;




%% Read gauge list
file_gauge_CA = 'basins_CA.csv';
opts=detectImportOptions(file_gauge_CA);
opts.VariableNamesLine = 1;
opts.Delimiter =',';
gauges_info= readtable(file_gauge_CA,opts, 'ReadVariableNames', true);
gauges_info.Name = strrep(gauges_info.Name, ',', '');
gauges_info.SID = double(gauges_info.ID);
gauges_info = unique(gauges_info,'rows');

%% Obs data read
for l =15%:length(gauges_info.SID)
    dis_dir_obs = 'USGS_streamfloW_1951/';
    file_obs = char(strcat(dis_dir_obs,num2str(gauges_info.SID(l),'%08d'),'_streamflow_qc.txt'));
    Obs_Q= readtable(file_obs);
    y= Obs_Q.Var2;
    m = Obs_Q.Var3;
    d = Obs_Q.Var4;
    date_record = [y, m, d]; % [year, month, day]

    Daily_Obs = Obs_Q.Var5; %ft3/s
    Daily_Obs = Daily_Obs * (12*2.54/100)^3; %m3/s


    [dates, ~, dateidx] = unique(date_record(:, 1), 'rows');
    maxima_obs = accumarray(dateidx, Daily_Obs, [], @nanmax);
    mask_obs = ~isnan(maxima_obs);
    maxima_obs = maxima_obs(mask_obs);
    maxima=maxima_obs;

    returnpV = 2:length(maxima); % number of return period years
    returnTp = 1-1./(returnpV);  % F = (1 - 1/T), not exceedence probability

    %% Obs

    figure
%     returnTp = 1-1./(returnpV);
    P = (1:length(returnpV))/(length(returnpV)+1); %cumulative probability distribution of the return periods, F
    Return = 1./(1 - P);   % T = 1/ (1-F)
    sorted = sort(maxima(returnpV), 'ascend');
    hold on
    scatter([Return],sorted, 'lineWidth',1.5);
    x = quantile(maxima, returnTp);

    m_obs = mean(x);
    s_obs = std(x);
    %% GEV
    p=gevfit(maxima);
    shape= p(1);
    scale = p(2);
    location = p(3);

    Gev = gevinv(returnTp,shape,scale,location);
    hold on

    m_sim = mean(Gev);
    s_sim = std(Gev);

    R = corrcoef(x,Gev);
    corr = R(2);

    SS_Gev = corr^2 - (corr - (s_sim/s_obs))^2 - ((m_sim-m_obs)/s_obs)^2;

    hold on
    semilogx([returnpV],Gev, 'lineWidth',1.5);

    %% GPD
    p=gpfit(maxima);

    shape= p(1);
    scale = p(2);
    gpd = gpinv(returnTp,shape,scale);
    hold on



    m_sim = mean(gpd);
    s_sim = std(gpd);

    R = corrcoef(x,gpd);
    corr = R(2);

    SS_GPD = corr^2 - (corr - (s_sim/s_obs))^2 - ((m_sim-m_obs)/s_obs)^2;
    semilogx([returnpV],gpd, 'lineWidth',1.5);
    hold on
    %% LP3
    [alpha, beta, xi, Gamma] = pearson3_fit(maxima) ;
    lp3 = pearson3_inv(returnTp,alpha,beta,xi, Gamma);
    hold on

    m_sim = mean(lp3);
    s_sim = std(lp3);

    R = corrcoef(x,lp3);
    corr = R(2);

    SS_LP3 = corr^2 - (corr - (s_sim/s_obs))^2 - ((m_sim-m_obs)/s_obs)^2;
    semilogx([returnpV],lp3, 'lineWidth',1.5);


    ax = gca;
    ax.YAxis.Exponent = 0;
    ax.XAxis.Exponent = 0;
    legend('Annual Max (Obs)', strcat('GEV (', num2str(SS_Gev, '%.2f'), ')'), strcat('GP (', num2str(SS_GPD, '%0.2f'), ')'),strcat('LP3 (', num2str(SS_LP3, '%.2f'), ')'))
    grid on
    xlabel('Return Period (Years)')
    ylabel('Discharge (m^3/s)')
    % title('Fitted Distribution at Klamath River in CA')
    set(gca,'FontSize', 16,'fontweight','bold');
    box on
end



