%% GriessingerNewFigure2024
% This script simulates different models (Mixed Strategy called "Rand",
% Reinforcement Learning "RL", Fictitious, Influence, Devaine 2014's Infl-1)
% against each other in 3 repeated strategic games with different payoffs
% matrices (Matching Pennies, Inspector Game of Hampton et al. 2008,
% Inspector Game of Griessinger et al. 2026)
%
% INPUTS:
%     N.A.
%
% OUTPUTS:
%     simulation results stored in a series of matrices, which are for the
%     publication saved as e.g., FigureS2-2026-optimParams-withP(Nash).mat
%     The script plots 2 main figures (similar to Fig S2. in Griessinger et
%     al. 2026): for each of the 3 games (columns) the average metric for
%     all simulation experiments launched between model N as Player 1
%     against model M as Player 2, with the following metrics:
%     - line 1: Total Point Difference between Player 1 and Player 2
%     - line 2: Total Win Difference between Player 1 and Player 2
%     - line 3: Average deviation from Mixed Strategy Nash Equilibrium of Player 1
%     - line 4: Average deviation from Mixed Strategy Nash Equilibrium of Player 2
% 
%     created 30 May 2024
%     by Mehdi Khamassi
%     last modified 17 July 2026
%     by Mehdi Khamassi
%
%     correspondence: firstname (dot) lastname (at) upmc (dot) fr 

%% TASK PARAMETERS
nTask = 3; % Matching Pennies, Hampton, Griessinger
nModel = 5; % Rand, QL, Fictitious, Influence, Infl-1
nExpe = 100; % nb of experiments
nTrial = 100; % trials within one experiment
probaInit = [1/2 1/2 1/3; 1/2 1/5 1/3]; % (Player1 Player2) x (Matching Pennies, Hampton, Griessinger)
plotHisto = false; % plot all intermediate histograms?
plotMatrice = true; % plot final matrix?

%% LOGS FOR FIGURE PLOTS
% scorePerExpe = zeros(nModel,nModel,nExpe); % score per pair of models per expe
% winPerExpe = zeros(nModel,nModel,nExpe); % victories per pair of models per expe
% expe are: matching penny, hampton, griessinger
ptDiffPerExpe = zeros(nModel,nModel,nTask); % pt diff per pair of models per expee
winDiffPerExpe = zeros(nModel,nModel,nTask); % pt diff per pair of models per expe
MSNEP1 = zeros(nModel,nModel,nTask); % MSNE of Player 1 per expe
MSNEP2 = zeros(nModel,nModel,nTask); % MSNE of Player 2 per expe

%% MODEL PARAMETERS
% initialize model parameters
%% Hampton model params
% initialize QL models
alphaQ = [0.11 0.16];
betaQ = [0.025 0.011];
% initialize Fictitious models
alphaF = [0.1 0.22];
betaF = [0.056 0.036];
% initialize Influence models
alphaI = [0.21 0.038];
betaI = [0.09 0.059];
kappaI = [0.0011 0.043];
%% Griessinger model params
% -> unknown
% except an histogram of etha and lambda (i.e. alphaI and kappaI in
% Influence model) in Figure S9

%% Optimal model params
% initialize Random model
probaA = 0.8;
probaB = 0.8;
% initialize QL models
alphaQ = [0.05 0.05];
betaQ = [1 1];
% initialize Fictitious models
alphaF = [0.2 0.2];
betaF = [0.1 0.1];
% initialize Influence models
alphaI = [0.038 0.038];
betaI = [1 1];
kappaI = [0.0043 0.0043];

%% Optimal model params
% initialize Random model
probaA = 0.8;
probaB = 0.8;
% initialize QL models
alphaQ = [0.2 0.2]; %[0.001 0.001];  [0.5 0.5];
betaQ = [1 1];      %[2 2];          [0.1 0.1];
% initialize Fictitious models
alphaF = [0.3 0.3]; %[0.8 0.8]; %[0.2 0.2];  [0.5 0.5];
betaF = [0.5 0.5]; %[0.25 0.25]; %[2 2];     [0.1 0.1];
% initialize Influence models
alphaI = [0.3 0.3]; %[0.5 0.5]; % [0.3 0.3];
betaI = [0.75 0.75]; %[0.2 0.2]; % [0.75 0.75]; 
kappaI = [0.0043 0.0043]; %[0.0043 0.0043]; %[0.9 0.9];
% initialize Devaine 2014's Infl-1 model
epsilon = 10^-6; % "Normalization" parameter
alphaD = [0.25 0.25];  %[0.3 0.3]; or [0.3 0.3];      [0.038 0.038]; % 
betaD = [2.75 2.75]; % 2.75 or 3, for alpha 0.25; >=4 high max gains for both P1 and P2 %OLD: betaD = [0.75 0.75]; %[0.65 0.65]; or [0.75 0.75];     [0.2 0.2];
% variable: kappaD = [0.0043 0.0043];  %[0.9 0.9]; or [0.0043 0.0043]; % 0.0043 0.05 0.95 Hampton: 0.0011 0.043
lambdaD = [0.043 0.043];  %[0.9 0.9]; or [0.0043 0.0043]; % 0.0043 0.05 0.95 Hampton: 0.0011 0.043
kappaD = [lambdaD(1)/betaD(1) lambdaD(2)/betaD(2)];

%% Params for replicating Teobaldo's figures
% initialize Random model
probaA = 0.8;
probaB = 0.8;
% initialize QL models
alphaQ = [0.2 0.2];
betaQ = [1 1];
% initialize Fictitious models
alphaF = [0.05 0.05];
betaF = [0.1 0.1]; % between 0.1 and 0.5
% initialize Influence models
alphaI = [0.3 0.3];
betaI = [0.75 0.75];
kappaI = [0.0043 0.0043];
% initialize Devaine 2014's Infl-1 model
epsilon = 10^-6; % "Normalization" parameter
alphaD = [0.05 0.05]; %[0.015 0.015];
betaD = [1 1];
lambdaD = [0.043 0.043];
kappaD = [lambdaD(1)/betaD(1) lambdaD(2)/betaD(2)];

% Teobaldo's Personalized Colors for Plots 
TurquoiseP1 = [0.32 0.62 0.55]; TurquoiseP2 = [0.48 0.72 0.68]; PinkP1 = [0.87    0.57    0.87]; PinkP2= [0.92 0.7 0.92]; GreenP = [116/255, 192/255, 106/255]; BlueP = [120/255, 164/255, 195/255]; RedP = [238/255, 102/255, 111/255]; VioletP = [0.73    0.63    0.90];  BlackP = [0.33 0.33 0.33]; GreyP= [0.66, 0.66, 0.66]; OrangeP = [0.95    0.70    0.20]; BlueP2= [0.2,0.5,1];
colorgrad1=colorGradient(TurquoiseP1,[1,1,1],10000); colorgrad2=colorGradient([1,1,1],PinkP1,10000);
colormap([colorgrad1;colorgrad2]);
logScale = false;

% run experiments
for model1 = 1:nModel
    for model2 = 1:nModel

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        %% simulating the Matching Pennies task
        idExpe = 1;
        % and storing the point difference between players
        choiceToPoints = zeros(2,2,2);
        choiceToPoints(:,:,1) = [-50 50; 50 -50];
        choiceToPoints(:,:,2) = [50 -50; -50 50];
        points = zeros(nExpe,2); % pts earned by Player 1 (employee) & 2 (employer)
        wins = zeros(nExpe,2); % victories by Player 1 (employee) & 2 (employer)
        pA = zeros(nExpe,2); % proportion of A|a choice by Player 1 (employee) & 2 (employer)
        
        for expe = 1:nExpe
            % initialize Rand models
            if (drand01([0.5 0.5]) > 1)
                probaA = 1 - probaA;
            end
            if (drand01([0.5 0.5]) > 1)
                probaB = 1 - probaB;
            end

            % initialize QL models
            Q1 = zeros(1,2);
            Q2 = zeros(1,2);
        
            % initialize Fictitious models
            P1 = probaInit(1,1) * ones(1,2);
            P2 = probaInit(2,1) * ones(1,2);

            % initialize Influence models
            I1 = probaInit(1,1) * ones(1,2);
            I2 = probaInit(2,1) * ones(1,2);

            % initialize Devaine 2014's Infl-1 model
            pstar = probaInit(1,1);
            qstar = probaInit(2,1);

            % store all choices per expe
            allChoices = zeros(nTrial,2); % nb choices of A|a per Expe by Player 1 (employee) & 2 (employer)
            allPs = zeros(nTrial,4); % storing the sequence of P1s and P2s

            for n=1:nTrial
                % players' choices
                switch (model1)
                    case 1 % Rand
                        choices(1) = drand01([probaA (1-probaA)]);
                    case 2 % QL
                        choices(1) = valueBasedDecision(Q1, 'softmax', betaQ(1), 0);
                    case 3 % Fictitious
                        [choices(1), proba1] = valueBasedDecision([(1-2*P1(1)) (2*P1(1)-1)], 'softmax', betaF(1), 0);
                    case 4 % Influence
                        [choices(1), proba1] = valueBasedDecision([(1-2*I1(1)) (2*I1(1)-1)], 'softmax', betaI(1), 0);
                    case 5 % Devaine 2014's Infl-1
                        [choices(1), proba1] = valueBasedDecision([(1-2*qstar) (2*qstar-1)], 'softmax', betaD(1), 0);
                end
                switch (model2)
                    case 1 % Rand
                        choices(2) = drand01([probaA (1-probaA)]);
                    case 2 % QL
                        choices(2) = valueBasedDecision(Q2, 'softmax', betaQ(2), 0);
                    case 3 % Fictitious
                        [choices(2), proba1] = valueBasedDecision([(2*P2(1)-1) (1-2*P2(1))], 'softmax', betaF(2), 0);
                    case 4 % Influence
                        [choices(2), proba1] = valueBasedDecision([(2*I2(1)-1) (1-2*I2(1))], 'softmax', betaI(2), 0);
                    case 5 % Devaine 2014's Infl-1
                        [choices(2), proba1] = valueBasedDecision([(2*pstar-1) (1-2*pstar)], 'softmax', betaD(2), 0);
                end

                % storing the choices of the trial
                allChoices(n,:) = [choices(1) choices(2)];

                % computing the pay-off
                payoff = reshape(choiceToPoints(choices(1),choices(2),:),1,2);
                wins(expe,:) = wins(expe,:) + (payoff+50)/100;
                points(expe,:) = points(expe,:) + payoff;

                % players learn
                switch (model1)
                    case 2 % QL
                        Q1(choices(1)) = Q1(choices(1)) + alphaQ(1) * (payoff(1) - Q1(choices(1)));
                    case 3 % Fictitious
                        P1(choices(2)) = P1(choices(2)) + alphaF(1) * (1 - P1(choices(2)));
                        P1(3-choices(2)) = P1(3-choices(2)) + alphaF(1) * (0 - P1(3-choices(2)));
                        % STORING THE LOGS
                        allPs(n,1:2) = P1;
                    case 4 % Influence
                        % SECOND-ORDER TERM
                        % Proba with which I estimate that the opponent estimates that I would work
                        pstarstar = 1/2 - log((1 - I1(1)) / I1(1)) / (4 * betaI(1));
                        % NORMALIZATION
                        if pstarstar < epsilon ; pstarstar = epsilon; elseif pstarstar > (1-epsilon); pstarstar = (1-epsilon); end
                        % UPDATING ESTIMATE OF OPPONENT CHOICE PROBA
                        if (choices(1) == 1) % I have worked
                            I1(choices(2)) = I1(choices(2)) + alphaI(1) * (1 - I1(choices(2))) + 4 * kappaI(1) * betaI(1) * I1(choices(2)) * (1 - I1(choices(2))) * (1 - pstarstar);
                            I1(3-choices(2)) = I1(3-choices(2)) + alphaI(1) * (0 - I1(3-choices(2))) + 4 * kappaI(1) * betaI(1) * I1(3-choices(2)) * (1 - I1(3-choices(2))) * (1 - pstarstar);
                        else % I have shirked
                            I1(choices(2)) = I1(choices(2)) + alphaI(1) * (1 - I1(choices(2))) + 4 * kappaI(1) * betaI(1) * I1(choices(2)) * (1 - I1(choices(2))) * (0 - pstarstar);
                            I1(3-choices(2)) = I1(3-choices(2)) + alphaI(1) * (0 - I1(3-choices(2))) + 4 * kappaI(1) * betaI(1) * I1(3-choices(2)) * (1 - I1(3-choices(2))) * (0 - pstarstar);
                        end
                        % NORMALIZATION 1 (TEOBALDO'S)
                        %if pstar < epsilon; pstar = epsilon; elseif pstar > (1-epsilon); pstar = (1-epsilon); end
                        if I1(1) < epsilon; I1(1) = epsilon; elseif I1(1) > (1-epsilon); I1(1) = (1-epsilon); end
                        if I1(2) < epsilon; I1(2) = epsilon; elseif I1(2) > (1-epsilon); I1(2) = (1-epsilon); end
                        % NORMALIZATION
                        I1 = I1 / sum(I1);
                        % STORING THE LOGS
                        allPs(n,1:2) = I1;
                    case 5 % Devaine 2014's Infl-1
                        % adapted (2026) from Teobaldo's code
                        % a) 2nd Order Update : estimation of the own's action proba as estimated by the opponent through a fictitious play (inferred probabilities that the opponent has of the subject) : such second order beliefs are inferred by the agent directly from the inferred opponent?s strategy by inverting the inferred probabilities of the opponent?s actions estimated with it's APE update
                        pstarstar = 1/2 - ((1 / (4 * betaD(1))) * log((1 - qstar) / qstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
                        % NORMALIZATION
                        if pstarstar < epsilon ; pstarstar = epsilon; elseif pstarstar > (1-epsilon); pstarstar = (1-epsilon); end
                        % b) 1st Order Update : Opponent had seen an action from the subject (the one that maximize her gain depending on her own move) therefore :
                        if (choices(1) == 1) % I have worked
                            qstar = qstar + alphaD(1) * (mod(choices(2),2) - qstar) + 4 * kappaD(1) * betaD(1) * qstar * (1 - qstar) * (1 - pstarstar);
                        else % I have shirked
                            qstar = qstar + alphaD(1) * (mod(choices(2),2) - qstar) + 4 * kappaD(1) * betaD(1) * qstar * (1 - qstar) * (0 - pstarstar);
                        end
                        % NORMALIZATION (TEOBALDO'S)
                        if qstar < epsilon; qstar = epsilon; elseif qstar > (1-epsilon); qstar = (1-epsilon); end
                        % STORING THE LOGS
                        allPs(n,1:2) = [qstar (1-qstar)];
                end
                switch (model2)
                    case 2 % QL
                        Q2(choices(2)) = Q2(choices(2)) + alphaQ(2) * (payoff(2) - Q2(choices(2)));
                    case 3 % Fictitious
                        P2(choices(1)) = P2(choices(1)) + alphaF(2) * (1 - P2(choices(1)));
                        P2(3-choices(1)) = P2(3-choices(1)) + alphaF(2) * (0 - P2(3-choices(1)));
                    case 4 % Influence
                        % SECOND-ORDER TERM
                        % Proba with which I estimate that the opponent estimates that I would work
                        qstarstar = 1/2 + log((1 - I2(1)) / I2(1)) / (4 * betaI(2));
                        % NORMALIZATION
                        if qstarstar < epsilon ; qstarstar = epsilon; elseif qstarstar > (1-epsilon); qstarstar = (1-epsilon); end
                        % UPDATING ESTIMATE OF OPPONENT CHOICE PROBA
                        if (choices(2) == 1) % I have not inspected
                            I2(choices(1)) = I2(choices(1)) + alphaI(2) * (1 - I2(choices(1))) - 4 * kappaI(2) * betaI(2) * I2(choices(1)) * (1 - I2(choices(1))) * (1 - qstarstar);
                            I2(3-choices(1)) = I2(3-choices(1)) + alphaI(2) * (0 - I2(3-choices(1))) - 4 * kappaI(2) * betaI(2) * I2(3-choices(1)) * (1 - I2(3-choices(1))) * (1 - qstarstar);
                        else % I have inspected
                            I2(choices(1)) = I2(choices(1)) + alphaI(2) * (1 - I2(choices(1))) - 4 * kappaI(2) * betaI(2) * I2(choices(1)) * (1 - I2(choices(1))) * (0 - qstarstar);
                            I2(3-choices(1)) = I2(3-choices(1)) + alphaI(2) * (0 - I2(3-choices(1))) - 4 * kappaI(2) * betaI(2) * I2(3-choices(1)) * (1 - I2(3-choices(1))) * (0 - qstarstar);
                        end
                        % NORMALIZATION 1 (TEOBALDO'S)
                        if I2(1) < epsilon; I2(1) = epsilon; elseif I2(1) > (1-epsilon); I2(1) = (1-epsilon); end
                        if I2(2) < epsilon; I2(2) = epsilon; elseif I2(2) > (1-epsilon); I2(2) = (1-epsilon); end
                        % NORMALIZATION
                        I2 = I2 / sum(I2);
                        % STORING THE LOGS
                        allPs(n,3:4) = I2;
                    case 5 % Devaine 2014's Infl-1
                        % adapted (2026) from Teobaldo's code
                        % a) 2nd Order Update : estimation of the own's action proba as estimated by the opponent through a fictitious play (inferred probabilities that the opponent has of the subject) : such second order beliefs are inferred by the agent directly from the inferred opponent?s strategy by inverting the inferred probabilities of the opponent?s actions estimated with it's APE update
                        qstarstar = 1/2 + ((1 / (4 * betaD(2))) * log((1 - pstar) / pstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
                        % NORMALIZATION
                        if qstarstar < epsilon ; qstarstar = epsilon; elseif qstarstar > (1-epsilon); qstarstar = (1-epsilon); end
                        % b) 1st Order Update : Opponent had seen an action from the subject (the one that maximize her gain depending on her own move) therefore :
                        if (choices(2) == 1) % I have worked
                            pstar = pstar + alphaD(2) * (mod(choices(1),2) - pstar) - 4 * kappaD(2) * betaD(2) * pstar * (1 - pstar) * (1 - qstarstar);
                        else % I have shirked
                            pstar = pstar + alphaD(2) * (mod(choices(1),2) - pstar) - 4 * kappaD(2) * betaD(2) * pstar * (1 - pstar) * (0 - qstarstar);
                        end
                        % NORMALIZATION (TEOBALDO'S)
                        if pstar < epsilon; pstar = epsilon; elseif pstar > (1-epsilon); pstar = (1-epsilon); end
                        % STORING THE LOGS
                        allPs(n,3:4) = [pstar (1-pstar)];
                end
            end
            % LOGS
            %[expe n wins(expe,:) payoff points(expe,:)]
            %[[Q1 P1 points(expe,1)/100];[Q2 P2 points(expe,2)/100]]
            % scorePerExpe(model1,model2,expe) = mean(points(:,2)-points(:,1));
            % winPerExpe(model1,model2,expe) = mean(wins(:,2)-wins(:,1));

            % storing the proportion of choice of A|a per player
            % during the second half (nTrial/2) of the experiment
            pA(expe,:) = mean(2-allChoices(nTrial/2+1:end,:));
        end % end of loop over experiments
        ptDiffPerExpe(model1,model2,idExpe) = mean(points(:,1)-points(:,2));
        winDiffPerExpe(model1,model2,idExpe) = mean(wins(:,1)-wins(:,2));
        MSNEP1(model1,model2,idExpe) = mean(pA(:,1));
        MSNEP2(model1,model2,idExpe) = mean(pA(:,2));

        %% FIGURES
        if (plotHisto)
            % plot histogram of scores
            figure
            subplot(2,3,1)
            hist(points)
            xlabel('nb of points per experiment','FontSize',18,'FontName','Arial')
            ylabel('nb of experiments','FontSize',18,'FontName','Arial')
            switch (model1)
                case 1 % Rand
                    titre = 'Matching Pennies: Rand vs. ';
                case 2 % QL
                    titre = 'Matching Pennies: QL vs. ';
                case 3 % Fictitious
                    titre = 'Matching Pennies: Fictitious vs. ';
                case 4 % Influence
                    titre = 'Matching Pennies: Influence vs. ';
                case 5 % Infl-1
                    titre = 'Matching Pennies: Infl-1 vs. ';
            end
            switch (model2)
                case 1 % Rand
                    titre = [titre 'Rand'];
                case 2 % QL
                    titre = [titre 'QL'];
                case 3 % Fictitious
                    titre = [titre 'Fictitious'];
                case 4 % Influence
                    titre = [titre 'Influence'];
                case 5 % Infl-1
                    titre = [titre 'Infl-1'];
            end
            title(titre,'FontSize',18,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',18,'FontName','Arial')
            axis square
            %print('-bestfit','Griessinger2024matchPenny-FictFict','-dpdf')
            
            % plot histogram of wins
            subplot(2,3,4)
            hist(wins)
            xlabel('nb of victories per experiment','FontSize',18,'FontName','Arial')
            ylabel('nb of experiments','FontSize',18,'FontName','Arial')
            title(titre,'FontSize',18,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',18,'FontName','Arial')
            axis square
        end % end of if (plotHistot)

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        %% simulating the Hampton task
        idExpe = 2;
        % and storing the point difference between players
        choiceToPoints = zeros(2,2,2);
        choiceToPoints(:,:,1) = [0 50; 50 0];
        choiceToPoints(:,:,2) = [100 0; 0 25];
        points = zeros(nExpe,2); % pts earned by Player 1 (employee) & 2 (employer)
        wins = zeros(nExpe,2); % victories by Player 1 (employee) & 2 (employer)
        pA = zeros(nExpe,2); % proportion of A|a choice by Player 1 (employee) & 2 (employer)

        for expe = 1:nExpe
            % initialize QL models
            Q1 = zeros(1,2);
            Q2 = zeros(1,2);
        
            % initialize Fictitious models
            P1 = probaInit(1,1) * ones(1,2);
            P2 = probaInit(2,1) * ones(1,2);

            % initialize Influence models
            I1 = probaInit(1,1) * ones(1,2);
            I2 = probaInit(2,1) * ones(1,2);

            % initialize Devaine 2014's Infl-1 model
            pstar = probaInit(1,2);
            qstar = probaInit(2,2);

            % store all choices per expe
            allChoices = zeros(nTrial,2); % nb choices of A|a per Expe by Player 1 (employee) & 2 (employer)
            allPs = zeros(nTrial,4); % storing the sequence of P1s and P2s

            for n=1:nTrial
                % players' choices
                switch (model1)
                    case 1 % Rand
                        choices(1) = drand01([probaA (1-probaA)]);
                    case 2 % QL
                        choices(1) = valueBasedDecision(Q1, 'softmax', betaQ(1), 0);
                    case 3 % Fictitious
                        [choices(1), proba1] = valueBasedDecision([(1-2*P1(1)) (2*P1(1)-1)], 'softmax', betaF(1), 0);
                    case 4 % Influence
                        pstarstar = 4/5 - log((1 - I1(1)) / I1(1)) / (5 * betaI(1));
                        [choices(1), proba1] = valueBasedDecision([(1-2*I1(1)) (2*I1(1)-1)], 'softmax', betaI(1), 0);
                    case 5 % Devaine 2014's Infl-1
                        [choices(1), proba1] = valueBasedDecision([(1-2*qstar) (2*qstar-1)], 'softmax', betaD(1), 0);
                end
                switch (model2)
                    case 1 % Rand
                        choices(2) = drand01([probaB (1-probaB)]);
                    case 2 % QL
                        choices(2) = valueBasedDecision(Q2, 'softmax', betaQ(2), 0);
                    case 3 % Fictitious
                        [choices(2), proba1] = valueBasedDecision([(2*P2(1)-1) (1-2*P2(1))], 'softmax', betaF(2), 0);
                    case 4 % Influence
                        qstarstar = 1/2 + log((1 - I2(1)) / I2(1)) / (4 * betaI(2));
                        [choices(2), proba1] = valueBasedDecision([(2*I2(1)-1) (1-2*I2(1))], 'softmax', betaI(2), 0);
                    case 5 % Devaine 2014's Infl-1
                        [choices(2), proba1] = valueBasedDecision([(2*pstar-1) (1-2*pstar)], 'softmax', betaD(2), 0);
                end

                % storing the choices of the trial
                allChoices(n,:) = [choices(1) choices(2)];

                % computing the pay-off
                payoff = reshape(choiceToPoints(choices(1),choices(2),:),1,2);
                wins(expe,:) = wins(expe,:) + payoff/max(payoff);
                points(expe,:) = points(expe,:) + payoff;

                % players learn
                switch (model1)
                    case 2 % QL
                        Q1(choices(1)) = Q1(choices(1)) + alphaQ(1) * (payoff(1) - Q1(choices(1)));
                    case 3 % Fictitious
                        P1(choices(2)) = P1(choices(2)) + alphaF(1) * (1 - P1(choices(2)));
                        P1(3-choices(2)) = P1(3-choices(2)) + alphaF(1) * (0 - P1(3-choices(2)));
                        allPs(n,1:2) = P1;
                    case 4 % Influence
                        % SECOND-ORDER TERM
                        % Proba with which I estimate that the opponent estimates that I would work
                        pstarstar = 1/2 - log((1 - I1(1)) / I1(1)) / (4 * betaI(1));
                        % NORMALIZATION
                        if pstarstar < epsilon ; pstarstar = epsilon; elseif pstarstar > (1-epsilon); pstarstar = (1-epsilon); end
                        % UPDATING ESTIMATE OF OPPONENT CHOICE PROBA
                        if (choices(1) == 1) % I have worked
                            I1(choices(2)) = I1(choices(2)) + alphaI(1) * (1 - I1(choices(2))) + 4 * kappaI(1) * betaI(1) * I1(choices(2)) * (1 - I1(choices(2))) * (1 - pstarstar);
                            I1(3-choices(2)) = I1(3-choices(2)) + alphaI(1) * (0 - I1(3-choices(2))) + 4 * kappaI(1) * betaI(1) * I1(3-choices(2)) * (1 - I1(3-choices(2))) * (1 - pstarstar);
                        else % I have shirked
                            I1(choices(2)) = I1(choices(2)) + alphaI(1) * (1 - I1(choices(2))) + 4 * kappaI(1) * betaI(1) * I1(choices(2)) * (1 - I1(choices(2))) * (0 - pstarstar);
                            I1(3-choices(2)) = I1(3-choices(2)) + alphaI(1) * (0 - I1(3-choices(2))) + 4 * kappaI(1) * betaI(1) * I1(3-choices(2)) * (1 - I1(3-choices(2))) * (0 - pstarstar);
                        end
                        % NORMALIZATION 1 (TEOBALDO'S)
                        if I1(1) < epsilon; I1(1) = epsilon; elseif I1(1) > (1-epsilon); I1(1) = (1-epsilon); end
                        if I1(2) < epsilon; I1(2) = epsilon; elseif I1(2) > (1-epsilon); I1(2) = (1-epsilon); end
                        % NORMALIZATION
                        I1 = I1 / sum(I1);
                        % STORING THE LOGS
                        allPs(n,1:2) = I1;
                    case 5 % Devaine 2014's Infl-1
                        % adapted (2026) from Teobaldo's code
                        % a) 2nd Order Update : estimation of the own's action proba as estimated by the opponent through a fictitious play (inferred probabilities that the opponent has of the subject) : such second order beliefs are inferred by the agent directly from the inferred opponent?s strategy by inverting the inferred probabilities of the opponent?s actions estimated with it's APE update
                        pstarstar = 1/2 - ((1 / (4 * betaD(1))) * log((1 - qstar) / qstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
                        % NORMALIZATION
                        if pstarstar < epsilon ; pstarstar = epsilon; elseif pstarstar > (1-epsilon); pstarstar = (1-epsilon); end
                        % b) 1st Order Update : Opponent had seen an action from the subject (the one that maximize her gain depending on her own move) therefore :
                        if (choices(1) == 1) % I have worked
                            qstar = qstar + alphaD(1) * (mod(choices(2),2) - qstar) + 4 * kappaD(1) * betaD(1) * qstar * (1 - qstar) * (1 - pstarstar);
                        else % I have shirked
                            qstar = qstar + alphaD(1) * (mod(choices(2),2) - qstar) + 4 * kappaD(1) * betaD(1) * qstar * (1 - qstar) * (0 - pstarstar);
                        end
                        % NORMALIZATION (TEOBALDO'S)
                        if qstar < epsilon; qstar = epsilon; elseif qstar > (1-epsilon); qstar = (1-epsilon); end
                        % STORING THE LOGS
                        allPs(n,1:2) = [qstar (1-qstar)];
                end
                switch (model2)
                    case 2 % QL
                        Q2(choices(2)) = Q2(choices(2)) + alphaQ(2) * (payoff(2) - Q2(choices(2)));
                    case 3 % Fictitious
                        P2(choices(1)) = P2(choices(1)) + alphaF(2) * (1 - P2(choices(1)));
                        P2(3-choices(1)) = P2(3-choices(1)) + alphaF(2) * (0 - P2(3-choices(1)));
                        allPs(n,3:4) = P2;
                    case 4 % Influence
                        % SECOND-ORDER TERM
                        % Proba with which I estimate that the opponent estimates that I would work
                        qstarstar = 1/2 + log((1 - I2(1)) / I2(1)) / (4 * betaI(2));
                        % NORMALIZATION
                        if qstarstar < epsilon ; qstarstar = epsilon; elseif qstarstar > (1-epsilon); qstarstar = (1-epsilon); end
                        % UPDATING ESTIMATE OF OPPONENT CHOICE PROBA
                        if (choices(2) == 1) % I have not inspected
                            I2(choices(1)) = I2(choices(1)) + alphaI(2) * (1 - I2(choices(1))) - 4 * kappaI(2) * betaI(2) * I2(choices(1)) * (1 - I2(choices(1))) * (1 - qstarstar);
                            I2(3-choices(1)) = I2(3-choices(1)) + alphaI(2) * (0 - I2(3-choices(1))) - 4 * kappaI(2) * betaI(2) * I2(3-choices(1)) * (1 - I2(3-choices(1))) * (1 - qstarstar);
                        else % I have inspected
                            I2(choices(1)) = I2(choices(1)) + alphaI(2) * (1 - I2(choices(1))) - 4 * kappaI(2) * betaI(2) * I2(choices(1)) * (1 - I2(choices(1))) * (0 - qstarstar);
                            I2(3-choices(1)) = I2(3-choices(1)) + alphaI(2) * (0 - I2(3-choices(1))) - 4 * kappaI(2) * betaI(2) * I2(3-choices(1)) * (1 - I2(3-choices(1))) * (0 - qstarstar);
                        end
                        % NORMALIZATION 1 (TEOBALDO'S)
                        if I2(1) < epsilon; I2(1) = epsilon; elseif I2(1) > (1-epsilon); I2(1) = (1-epsilon); end
                        if I2(2) < epsilon; I2(2) = epsilon; elseif I2(2) > (1-epsilon); I2(2) = (1-epsilon); end
                        % NORMALIZATION
                        I2 = I2 / sum(I2);
                        % STORING THE LOGS
                        allPs(n,3:4) = I2;
                    case 5 % Devaine 2014's Infl-1
                        % adapted (2026) from Teobaldo's code
                        % a) 2nd Order Update : estimation of the own's action proba as estimated by the opponent through a fictitious play (inferred probabilities that the opponent has of the subject) : such second order beliefs are inferred by the agent directly from the inferred opponent?s strategy by inverting the inferred probabilities of the opponent?s actions estimated with it's APE update
                        qstarstar = 1/2 + ((1 / (4 * betaD(2))) * log((1 - pstar) / pstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
                        % NORMALIZATION
                        if qstarstar < epsilon ; qstarstar = epsilon; elseif qstarstar > (1-epsilon); qstarstar = (1-epsilon); end
                        % b) 1st Order Update : Opponent had seen an action from the subject (the one that maximize her gain depending on her own move) therefore :
                        if (choices(2) == 1) % I have worked
                            pstar = pstar + alphaD(2) * (mod(choices(1),2) - pstar) - 4 * kappaD(2) * betaD(2) * pstar * (1 - pstar) * (1 - qstarstar);
                        else % I have shirked
                            pstar = pstar + alphaD(2) * (mod(choices(1),2) - pstar) - 4 * kappaD(2) * betaD(2) * pstar * (1 - pstar) * (0 - qstarstar);
                        end
                        % NORMALIZATION (TEOBALDO'S)
                        if pstar < epsilon; pstar = epsilon; elseif pstar > (1-epsilon); pstar = (1-epsilon); end
                        % STORING THE LOGS
                        allPs(n,3:4) = [pstar (1-pstar)];
                end
            end
            % LOGS
            %[expe n wins(expe,:) payoff points(expe,:)]
            % scorePerExpe(model1,model2,expe) = mean(points(:,2)-points(:,1));
            % winPerExpe(model1,model2,expe) = mean(wins(:,2)-wins(:,1));

            % storing the proportion of choice of A|a per player
            % during the second half (nTrial/2) of the experiment
            pA(expe,:) = mean(2-allChoices(nTrial/2+1:end,:));
        end % end of loop over experiments
        ptDiffPerExpe(model1,model2,idExpe) = mean(points(:,1)-points(:,2));
        winDiffPerExpe(model1,model2,idExpe) = mean(wins(:,1)-wins(:,2));
        MSNEP1(model1,model2,idExpe) = mean(pA(:,1));
        MSNEP2(model1,model2,idExpe) = mean(pA(:,2));

        %% FIGURES
        if (plotHisto)
            % plot histogram of scores
            figure
            subplot(2,3,2)
            hist(points)
            xlabel('nb of points per experiment','FontSize',18,'FontName','Arial')
            ylabel('nb of experiments','FontSize',18,'FontName','Arial')
            switch (model1)
                case 1 % Rand
                    titre = 'Hampton: Rand vs. ';
                case 2 % QL
                    titre = 'Hampton: QL vs. ';
                case 3 % Fictitious
                    titre = 'Hampton: Fictitious vs. ';
                case 4 % Influence
                    titre = 'Hampton: Influence vs. ';
                case 5 % Infl-1
                    titre = 'Hampton: Infl-1 vs. ';
            end
            switch (model2)
                case 1 % Rand
                    titre = [titre 'Rand'];
                case 2 % QL
                    titre = [titre 'QL'];
                case 3 % Fictitious
                    titre = [titre 'Fictitious'];
                case 4 % Influence
                    titre = [titre 'Influence'];
                case 5 % Infl-1
                    titre = [titre 'Infl-1'];
            end
            title(titre,'FontSize',18,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',18,'FontName','Arial')
            axis square
            %print('-bestfit','Griessinger2024hampton-FictFict','-dpdf')
            
            % plot histogram of wins
            subplot(2,3,5)
            hist(wins)
            xlabel('nb of victories per experiment','FontSize',18,'FontName','Arial')
            ylabel('nb of experiments','FontSize',18,'FontName','Arial')
            title(titre,'FontSize',18,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',18,'FontName','Arial')
            axis square
        end % end of if (plotHistot)

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        %% simulating the Griessinger task
        idExpe = 3;
        % and storing the point difference between players
        choiceToPoints = zeros(2,2,2);
        choiceToPoints(:,:,1) = [0 50; 100 0];
        choiceToPoints(:,:,2) = [100 0; 0 50];
        points = zeros(nExpe,2); % pts earned by Player 1 (employee) & 2 (employer)
        wins = zeros(nExpe,2); % victories by Player 1 (employee) & 2 (employer)
        pA = zeros(nExpe,2); % proportion of A|a choice by Player 1 (employee) & 2 (employer)

        for expe = 1:nExpe
            % initialize QL models
            Q1 = zeros(1,2);
            Q2 = zeros(1,2);
        
            % initialize Fictitious models
            P1 = probaInit(1,3) * ones(1,2);
            P2 = probaInit(2,3) * ones(1,2);

            % initialize Influence models
            I1 = probaInit(1,3) * ones(1,2);
            I2 = probaInit(2,3) * ones(1,2);

            % initialize Devaine 2014's Infl-1 model
            pstar = probaInit(1,3);
            qstar = probaInit(2,3);

            % store all choices per expe
            allChoices = zeros(nTrial,2); % nb choices of A|a per Expe by Player 1 (employee) & 2 (employer)
            allPs = zeros(nTrial,4); % storing the sequence of P1s and P2s

            for n=1:nTrial
                % players' choices
                switch (model1)
                    case 1 % Rand
                        choices(1) = drand01([probaA (1-probaA)]);
                    case 2 % QL
                        [choices(1), probaRL] = valueBasedDecision(Q1, 'softmax', betaQ(1), 0);
                    case 3 % Fictitious
                        [choices(1), probaRL] = valueBasedDecision([(1-P1(1)) 2*P1(1)], 'softmax', betaF(1), 0);
                    case 4 % Influence
                        pstarstar = 1/3 - log((1 - I1(1)) / I1(1)) / (3 * betaI(1));
                        [choices(1), proba1] = valueBasedDecision([(1-I1(1)) 2*I1(1)], 'softmax', betaI(1), 0);
                    case 5 % Devaine 2014's Infl-1
                        [choices(1), proba1] = valueBasedDecision([(1-qstar) 2*qstar], 'softmax', betaD(1), 0);
                end
                switch (model2)
                    case 1 % Rand
                        choices(2) = drand01([probaB (1-probaB)]);
                    case 2 % QL
                        [choices(2), probaRL] = valueBasedDecision(Q2, 'softmax', betaQ(2), 0);
                    case 3 % Fictitious
                        [choices(2), probaRL] = valueBasedDecision([2*P2(1) (1-P2(1))], 'softmax', betaF(2), 0);
                    case 4 % Influence
                        qstarstar = 1/3 + log((1 - I2(1)) / I2(1)) / (3 * betaI(2));
                        [choices(2), proba1] = valueBasedDecision([2*I2(1) (1-I2(1))], 'softmax', betaI(2), 0);
                    case 5 % Devaine 2014's Infl-1
                        [choices(2), proba1] = valueBasedDecision([2*pstar (1-pstar)], 'softmax', betaD(2), 0);
                end

                % storing the choices of the trial
                allChoices(n,:) = [choices(1) choices(2)];

                % computing the pay-off
                payoff = reshape(choiceToPoints(choices(1),choices(2),:),1,2);
                wins(expe,:) = wins(expe,:) + payoff/max(payoff);
                points(expe,:) = points(expe,:) + payoff;

                % players learn
                switch (model1)
                    case 2 % QL
                        Q1(choices(1)) = Q1(choices(1)) + alphaQ(1) * (payoff(1) - Q1(choices(1)));
                    case 3 % Fictitious
                        P1(choices(2)) = P1(choices(2)) + alphaF(1) * (1 - P1(choices(2)));
                        P1(3-choices(2)) = P1(3-choices(2)) + alphaF(1) * (0 - P1(3-choices(2)));
                        allPs(n,1:2) = P1;
                    case 4 % Influence
                        % SECOND-ORDER TERM
                        % Proba with which I estimate that the opponent estimates that I would work
                        pstarstar = 1/3 - log((1 - I1(1)) / I1(1)) / (3 * betaI(1));
                        % NORMALIZATION
                        if pstarstar < epsilon ; pstarstar = epsilon; elseif pstarstar > (1-epsilon); pstarstar = (1-epsilon); end
                        % UPDATING ESTIMATE OF OPPONENT CHOICE PROBA
                        if (choices(1) == 1) % I have worked
                            I1(choices(2)) = I1(choices(2)) + alphaI(1) * (1 - I1(choices(2))) + 3 * kappaI(1) * betaI(1) * I1(choices(2)) * (1 - I1(choices(2))) * (1 - pstarstar);
                            I1(3-choices(2)) = I1(3-choices(2)) + alphaI(1) * (0 - I1(3-choices(2))) + 3 * kappaI(1) * betaI(1) * I1(3-choices(2)) * (1 - I1(3-choices(2))) * (1 - pstarstar);
                        else % I have shirked
                            I1(choices(2)) = I1(choices(2)) + alphaI(1) * (1 - I1(choices(2))) + 3 * kappaI(1) * betaI(1) * I1(choices(2)) * (1 - I1(choices(2))) * (0 - pstarstar);
                            I1(3-choices(2)) = I1(3-choices(2)) + alphaI(1) * (0 - I1(3-choices(2))) + 3 * kappaI(1) * betaI(1) * I1(3-choices(2)) * (1 - I1(3-choices(2))) * (0 - pstarstar);
                        end
                        % NORMALIZATION 1 (TEOBALDO'S)
                        if I1(1) < epsilon; I1(1) = epsilon; elseif I1(1) > (1-epsilon); I1(1) = (1-epsilon); end
                        if I1(2) < epsilon; I1(2) = epsilon; elseif I1(2) > (1-epsilon); I1(2) = (1-epsilon); end
                        % NORMALIZATION
                        I1 = I1 / sum(I1);
                        % STORING THE LOGS
                        allPs(n,1:2) = I1;
                    case 5 % Devaine 2014's Infl-1
                        % adapted (2026) from Teobaldo's code
                        % a) 2nd Order Update : estimation of the own's action proba as estimated by the opponent through a fictitious play (inferred probabilities that the opponent has of the subject) : such second order beliefs are inferred by the agent directly from the inferred opponent?s strategy by inverting the inferred probabilities of the opponent?s actions estimated with it's APE update
                        pstarstar = 1/3 - ((1 / (3 * betaD(1))) * log((1 - qstar) / qstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
                        % NORMALIZATION
                        if pstarstar < epsilon ; pstarstar = epsilon; elseif pstarstar > (1-epsilon); pstarstar = (1-epsilon); end
                        % b) 1st Order Update : Opponent had seen an action from the subject (the one that maximize her gain depending on her own move) therefore :
                        if (choices(1) == 1) % I have worked
                            qstar = qstar + alphaD(1) * (mod(choices(2),2) - qstar) + 3 * kappaD(1) * betaD(1) * qstar * (1 - qstar) * (1 - pstarstar);
                        else % I have shirked
                            qstar = qstar + alphaD(1) * (mod(choices(2),2) - qstar) + 3 * kappaD(1) * betaD(1) * qstar * (1 - qstar) * (0 - pstarstar);
                        end
                        % NORMALIZATION (TEOBALDO'S)
                        if qstar < epsilon; qstar = epsilon; elseif qstar > (1-epsilon); qstar = (1-epsilon); end
                        % STORING THE LOGS
                        allPs(n,1:2) = [qstar (1-qstar)];
                end
                switch (model2)
                    case 2 % QL
                        Q2(choices(2)) = Q2(choices(2)) + alphaQ(2) * (payoff(2) - Q2(choices(2)));
                    case 3 % Fictitious
                        P2(choices(1)) = P2(choices(1)) + alphaF(2) * (1 - P2(choices(1)));
                        P2(3-choices(1)) = P2(3-choices(1)) + alphaF(2) * (0 - P2(3-choices(1)));
                        allPs(n,3:4) = P2;
                    case 4 % Influence
                        % SECOND-ORDER TERM
                        % Proba with which I estimate that the opponent estimates that I would work
                        qstarstar = 1/3 + log((1 - I2(1)) / I2(1)) / (3 * betaI(2));
                        % NORMALIZATION
                        if qstarstar < epsilon ; qstarstar = epsilon; elseif qstarstar > (1-epsilon); qstarstar = (1-epsilon); end
                        % UPDATING ESTIMATE OF OPPONENT CHOICE PROBA
                        if (choices(2) == 1) % I have not inspected
                            I2(choices(1)) = I2(choices(1)) + alphaI(2) * (1 - I2(choices(1))) - 3 * kappaI(2) * betaI(2) * I2(choices(1)) * (1 - I2(choices(1))) * (1 - qstarstar);
                            I2(3-choices(1)) = I2(3-choices(1)) + alphaI(2) * (0 - I2(3-choices(1))) - 3 * kappaI(2) * betaI(2) * I2(3-choices(1)) * (1 - I2(3-choices(1))) * (1 - qstarstar);
                        else % I have inspected
                            I2(choices(1)) = I2(choices(1)) + alphaI(2) * (1 - I2(choices(1))) - 3 * kappaI(2) * betaI(2) * I2(choices(1)) * (1 - I2(choices(1))) * (0 - qstarstar);
                            I2(3-choices(1)) = I2(3-choices(1)) + alphaI(2) * (0 - I2(3-choices(1))) - 3 * kappaI(2) * betaI(2) * I2(3-choices(1)) * (1 - I2(3-choices(1))) * (0 - qstarstar);
                        end
                        % NORMALIZATION 1 (TEOBALDO'S)
                        if I2(1) < epsilon; I2(1) = epsilon; elseif I2(1) > (1-epsilon); I2(1) = (1-epsilon); end
                        if I2(2) < epsilon; I2(2) = epsilon; elseif I2(2) > (1-epsilon); I2(2) = (1-epsilon); end
                        % NORMALIZATION
                        I2 = I2 / sum(I2);
                        % STORING THE LOGS
                        allPs(n,3:4) = I2;
                    case 5 % Devaine 2014's Infl-1
                        % adapted (2026) from Teobaldo's code
                        % a) 2nd Order Update : estimation of the own's action proba as estimated by the opponent through a fictitious play (inferred probabilities that the opponent has of the subject) : such second order beliefs are inferred by the agent directly from the inferred opponent?s strategy by inverting the inferred probabilities of the opponent?s actions estimated with it's APE update
                        qstarstar = 1/3 - ((1 / (3 * betaD(2))) * log((1 - pstar) / pstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
                        % NORMALIZATION
                        if qstarstar < epsilon ; qstarstar = epsilon; elseif qstarstar > (1-epsilon); qstarstar = (1-epsilon); end
                        % b) 1st Order Update : Opponent had seen an action from the subject (the one that maximize her gain depending on her own move) therefore :
                        if (choices(2) == 1) % I have worked
                            pstar = pstar + alphaD(2) * (mod(choices(1),2) - pstar) - 3 * kappaD(2) * betaD(2) * pstar * (1 - pstar) * (1 - qstarstar);
                        else % I have shirked
                            pstar = pstar + alphaD(2) * (mod(choices(1),2) - pstar) - 3 * kappaD(2) * betaD(2) * pstar * (1 - pstar) * (0 - qstarstar);
                        end
                        % NORMALIZATION (TEOBALDO'S)
                        if pstar < epsilon; pstar = epsilon; elseif pstar > (1-epsilon); pstar = (1-epsilon); end
                        % STORING THE LOGS
                        allPs(n,3:4) = [pstar (1-pstar)];
                end
            end
            % LOGS
            %[expe n wins(expe,:) payoff points(expe,:)]
            % scorePerExpe(model1,model2,expe) = mean(points(:,2)-points(:,1));
            % winPerExpe(model1,model2,expe) = mean(wins(:,2)-wins(:,1));

            % storing the proportion of choice of A|a per player
            % during the second half (nTrial/2) of the experiment
            pA(expe,:) = mean(2-allChoices(nTrial/2+1:end,:));
        end % end of loop over experiments
        ptDiffPerExpe(model1,model2,idExpe) = mean(points(:,1)-points(:,2));
        winDiffPerExpe(model1,model2,idExpe) = mean(wins(:,1)-wins(:,2));
        MSNEP1(model1,model2,idExpe) = mean(pA(:,1));
        MSNEP2(model1,model2,idExpe) = mean(pA(:,2));

        %% FIGURES
        if (plotHisto)
            % plot histogram of scores
            subplot(2,3,3)
            hist(points)
            xlabel('nb of points per experiment','FontSize',18,'FontName','Arial')
            ylabel('nb of experiments','FontSize',18,'FontName','Arial')
            switch (model1)
                case 1 % Rand
                    titre = 'Griessinger: Rand vs. ';
                case 2 % QL
                    titre = 'Griessinger: QL vs. ';
                case 3 % Fictitious
                    titre = 'Griessinger: Fictitious vs. ';
                case 4 % Influence
                    titre = 'Griessinger: Influence vs. ';
                case 5 % Infl-1
                    titre = 'Griessinger: Infl-1 vs. ';
            end
            switch (model2)
                case 1 % Rand
                    titre = [titre 'Rand'];
                case 2 % QL
                    titre = [titre 'QL'];
                case 3 % Fictitious
                    titre = [titre 'Fictitious'];
                case 4 % Influence
                    titre = [titre 'Influence'];
                case 5 % Infl-1
                    titre = [titre 'Infl-1'];
            end
            title(titre,'FontSize',18,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',18,'FontName','Arial')
            axis square
            %print('-bestfit','Griessinger2024griessinger-FictFict','-dpdf')
            
            % plot histogram of wins
            subplot(2,3,6)
            hist(wins)
            xlabel('nb of victories per experiment','FontSize',18,'FontName','Arial')
            ylabel('nb of experiments','FontSize',18,'FontName','Arial')
            title(titre,'FontSize',18,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',18,'FontName','Arial')
            axis square
        end % end of if (plotHistot)
    end % end of loop over model 2
end % end of loop over model 1

%FINISH = 1
%scorePerExpe

%%%%%%%%%%%%%%%%%%%%
% %%% LOGSCALE PLOTS
% 
% FIG 1
if (logScale)
    % for k=1:nTask
    %     for iii=1:nModel
    %         if (matrixFig1(iii,k) > 0)
    %             matrixFig1log(iii,k) = log(matrixFig1(iii,k));
    %         end
    %         if (matrixFig1(iii,k) < 0)
    %             matrixFig1log(iii,k) = -1 * log(-1 * matrixFig1(iii,k));
    %         end
    %     end
    % end
    
    % FIG S2
    ptDiffPerExpeLog = ptDiffPerExpe;
    winDiffPerExpeLog = winDiffPerExpe;
    for k=1:nTask
        for iii=1:nModel
            for jjj=1:nModel
                if (ptDiffPerExpe(iii,jjj,k) > 0)
                    ptDiffPerExpeLog(iii,jjj,k) = log(ptDiffPerExpe(iii,jjj,k));
                end
                if (ptDiffPerExpe(iii,jjj,k) < 0)
                    ptDiffPerExpeLog(iii,jjj,k) = -1 * log(-1 * ptDiffPerExpe(iii,jjj,k));
                end
                if (winDiffPerExpe(iii,jjj,k) > 0)
                    winDiffPerExpeLog(iii,jjj,k) = log(winDiffPerExpe(iii,jjj,k));
                end
                if (winDiffPerExpe(iii,jjj,k) < 0)
                    winDiffPerExpeLog(iii,jjj,k) = -1 * log(-1 * winDiffPerExpe(iii,jjj,k));
                end
            end
        end
    end
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MATRIX FIGURE 1: Points and Wins
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
climparam = [1200 12]; % [3000 50] (largest range)
if (plotMatrice)
    % % pt diff per pair of models
    figure
    subplot(2,3,1)
    if (logScale)
        matrice = ptDiffPerExpeLog([5 3 2],[2 3 5],1);
        imagesc(matrice)
        %imagesc(log(matrice-min(min(matrice))+1))
        %set(gca,'ColorScale','log')
    else
        matrice = ptDiffPerExpe([5 3 2],[2 3 5],1);
        imagesc(matrice)
    end
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    %xlabel('SL Level Pl. 2','FontSize',10,'FontName','Arial')
    ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    title('Matching Pennies','FontSize',12,'FontName','Arial')
    %clim([-climparam(1) climparam(1)])
    %colormap([colorgrad1;colorgrad2]);
    %caxis([-log(3000) log(3000)])
    %colorbar('FontSize',11,'YTick',[-log(0.2 * 10000) -log(1000) -log(0.9 * 1000) -log(0.8 * 1000) -log(0.7 * 1000) -log(0.6 * 1000) -log(0.5 * 1000) -log(0.4 * 1000) -log(0.3 * 1000) -log(0.2 * 1000) -log(100) -log(0.9 * 100) -log(0.8 * 100) -log(0.7 * 100) -log(0.6 * 100) -log(0.5 * 100) -log(0.4 * 100) -log(0.3 * 100) -log(0.2 * 100) -log(10) -log(0.9 * 10) -log(0.8 * 10) -log(0.7 * 10) -log(0.6 * 10) -log(0.5 * 10) -log(0.4 * 10) -log(0.3 * 10) -log(0.2 * 10) log(1) log(0.2 * 10) log(0.3 * 10) log(0.4 * 10) log(0.5 * 10) log(0.6 * 10) log(0.7 * 10) log(0.8 * 10) log(0.9 * 10) log(10) log(0.2 * 100) log(0.3 * 100) log(0.4 * 100) log(0.5 * 100) log(0.6 * 100) log(0.7 * 100) log(0.8 * 100) log(0.9 * 100) log(100) log(0.2 * 1000) log(0.3 * 1000) log(0.4 * 1000) log(0.5 * 1000) log(0.6 * 1000) log(0.7 * 1000) log(0.8 * 1000) log(0.9 * 1000) log(1000) log(0.2 * 10000)],'YTickLabel',["","-1000","","","","","","","","","-100","","","","","","","","","-10","","","","","","","","","0","","","","","","","","","10","","","","","","","","","100","","","","","","","","","1000",""]);
    
    subplot(2,3,2)
    if (logScale)
        matrice = ptDiffPerExpeLog([5 3 2],[2 3 5],2);
        imagesc(matrice)
        %imagesc(log(matrice-min(min(matrice))+1))
        %set(gca,'ColorScale','log')
    else
        matrice = ptDiffPerExpe([5 3 2],[2 3 5],2);
        imagesc(matrice)
    end
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    %xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    %ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    title('Hampton','FontSize',12,'FontName','Arial')
    %clim([-climparam(1) climparam(1)])
    
    subplot(2,3,3)
    if (logScale)
        matrice = ptDiffPerExpeLog([5 3 2],[2 3 5],3);
        imagesc(matrice)
        %imagesc(log(matrice-min(min(matrice))+1))
        %set(gca,'ColorScale','log')
    else
        matrice = ptDiffPerExpe([5 3 2],[2 3 5],3);
        imagesc(matrice)
    end
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    %xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    %ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    title('Griessinger','FontSize',12,'FontName','Arial')
    cb = colorbar(); 
    yl = ylabel(cb,'Point Diff.','FontSize',12);
    %clim([-climparam(1) climparam(1)])
    
    subplot(2,3,4)
    if (logScale)
        matrice = winDiffPerExpeLog([5 3 2],[2 3 5],1);
        imagesc(matrice)
        %imagesc(log(matrice-min(min(matrice))+1))
        %set(gca,'ColorScale','log')
    else
        matrice = winDiffPerExpe([5 3 2],[2 3 5],1);
        imagesc(matrice)
    end
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')

    %colormap([colorgrad1;colorgrad2]);
    %caxis([0 log(2000)])
    %colorbar('FontSize',11,'YTick',[log(10^-1) log(0.2 * 1) log(0.3 * 1) log(0.4 * 1) log(0.5 * 1) log(0.6 * 1) log(0.7 * 1) log(0.8 * 1) log(0.9 * 1) log(1) log(0.2 * 10) log(0.3 * 10) log(0.4 * 10) log(0.5 * 10) log(0.6 * 10) log(0.7 * 10) log(0.8 * 10) log(0.9 * 10) log(10) log(0.2 * 100) log(0.3 * 100) log(0.4 * 100) log(0.5 * 100) log(0.6 * 100) log(0.7 * 100) log(0.8 * 100) log(0.9 * 100) log(100) log(0.2 * 1000) log(0.3 * 1000) log(0.4 * 1000) log(0.5 * 1000) log(0.6 * 1000) log(0.7 * 1000) log(0.8 * 1000) log(0.9 * 1000) log(1000)],'YTickLabel',["0.1","","","","","","","","","1","","","","","","","","","10","","","","","","","","","100","","","","","","","","","1000"]);

    % c=[1 10 100 1000 10000];
    % caxis(log([c(1) c(length(c))]))
    % colorbar('FontSize',11,'YTick',log(c),'YTickLabel',c);
    % colorbar('FontSize',11,'YTick',[log(10^-1) log(1) log(10) log(100) log(1000)],'YTickLabel',[10^-1 1 10 100 1000]);

    % colorbar('FontSize',11,'YTick',log([1 10/4 10/3 10/2 10 100/4 100/3 100/2 100 1000/4 1000/3 1000/2 1000 10000/4 10000/3 10000/2 10000]),'YTickLabel', []);
    % colorbar('FontSize',11,'YTick',log([1 10/4 10/3 10/2 10 100/4 100/3 100/2 100 1000/4 1000/3 1000/2 1000 10000/4 10000/3 10000/2 10000]),'YTickLabel',[num2str(10^0) '' '' '' num2str(10^1) '' '' '' num2str(10^2) '' '' '' num2str(10^3) '' '' '' num2str(10^4)]);

    % colorbar('FontSize',11,'YTick',log([1 10 100 1000 10000]),'YTickLabel', []);
    % caxis([0 log(2000)])
    % colorbar('FontSize',11,'YTick',log(1920),'YTickLabel',[0 1 10 100 1000 10000]);
    %title('Matching Pennies','FontSize',12,'FontName','Arial')
    %clim([-climparam(2) climparam(2)])
    %colormap([colorgrad1;colorgrad2]);
    %caxis([-log(50) log(50)])
    %colorbar('FontSize',11,'YTick',[-log(0.5 * 100) -log(0.4 * 100) -log(0.3 * 100) -log(0.2 * 100) -log(10) -log(0.9 * 10) -log(0.8 * 10) -log(0.7 * 10) -log(0.6 * 10) -log(0.5 * 10) -log(0.4 * 10) -log(0.3 * 10) -log(0.2 * 10) log(1) log(0.2 * 10) log(0.3 * 10) log(0.4 * 10) log(0.5 * 10) log(0.6 * 10) log(0.7 * 10) log(0.8 * 10) log(0.9 * 10) log(10) log(0.2 * 100) log(0.3 * 100) log(0.4 * 100) log(0.5 * 100)],'YTickLabel',["","","","","-10","","","","","","","","","0","","","","","","","","","10","","","",""]);
    
    subplot(2,3,5)
    if (logScale)
        matrice = winDiffPerExpeLog([5 3 2],[2 3 5],2);
        imagesc(matrice)
        %imagesc(log(matrice-min(min(matrice))+1))
        %set(gca,'ColorScale','log')
    else
        matrice = winDiffPerExpe([5 3 2],[2 3 5],2);
        imagesc(matrice)
    end
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    %ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    %title('Hampton','FontSize',12,'FontName','Arial')
    %clim([-climparam(2) climparam(2)])
    
    subplot(2,3,6)
    if (logScale)
        matrice = winDiffPerExpeLog([5 3 2],[2 3 5],3);
        imagesc(matrice)
        %imagesc(log(matrice-min(min(matrice))+1))
        %set(gca,'ColorScale','log')
    else
        matrice = winDiffPerExpe([5 3 2],[2 3 5],3);
        imagesc(matrice)
    end
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    %ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    %title('Griessinger','FontSize',12,'FontName','Arial')
    cb = colorbar(); 
    yl = ylabel(cb,'Win Diff.','FontSize',12);
    %set(gcf,'position',[200,200,1400,700])
    %clim([-climparam(2) climparam(2)])

    % Teobaldo's colorscale (from Turquoise to Pink)
    colorgrad1=colorGradient(TurquoiseP1,[1,1,1],10000); colorgrad2=colorGradient([1,1,1],PinkP1,10000);
    colormap([colorgrad1;colorgrad2]);
    
    %colorbar("Ticks",[0.01 0.992],"TickLabels",[0 1],"FontSize",18)
    % ax = gca(); 
    % yyaxis right
    % cb = colorbar(); 
    % yl = ylabel(cb,'Power (db)','FontSize',16);
    % yl.Position(1) = min(xlim(cb));
    % yl.VerticalAlignment = 'bottom';
    % ax.PositionConstraint = 'innerposition';
    % cb.Position(1) = cb.Position(1) + 0.05;
    
    %print('-bestfit','Griessinger2024matchPenny-FictFict','-dpdf')
end % end of if (plotMatrice)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MATRIX FIGURE 1: P1(Nash) P2(Nash)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if (plotMatrice) % &&(false)
    % % pt diff per pair of models
    figure

    PARL = MSNEP1;
    joueur = 'P1';
    MSNE = 'a';

    subplot(2,3,1)
    imagesc(PARL([5 3 2],[2 3 5],1))
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    %xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    title('Matching Pennies','FontSize',12,'FontName','Arial')
    clim([0 1])
    %colormap([colorgrad1;colorgrad2]);
    %caxis([-log(3000) log(3000)])
    %colorbar('FontSize',11,'YTick',[-log(0.2 * 10000) -log(1000) -log(0.9 * 1000) -log(0.8 * 1000) -log(0.7 * 1000) -log(0.6 * 1000) -log(0.5 * 1000) -log(0.4 * 1000) -log(0.3 * 1000) -log(0.2 * 1000) -log(100) -log(0.9 * 100) -log(0.8 * 100) -log(0.7 * 100) -log(0.6 * 100) -log(0.5 * 100) -log(0.4 * 100) -log(0.3 * 100) -log(0.2 * 100) -log(10) -log(0.9 * 10) -log(0.8 * 10) -log(0.7 * 10) -log(0.6 * 10) -log(0.5 * 10) -log(0.4 * 10) -log(0.3 * 10) -log(0.2 * 10) log(1) log(0.2 * 10) log(0.3 * 10) log(0.4 * 10) log(0.5 * 10) log(0.6 * 10) log(0.7 * 10) log(0.8 * 10) log(0.9 * 10) log(10) log(0.2 * 100) log(0.3 * 100) log(0.4 * 100) log(0.5 * 100) log(0.6 * 100) log(0.7 * 100) log(0.8 * 100) log(0.9 * 100) log(100) log(0.2 * 1000) log(0.3 * 1000) log(0.4 * 1000) log(0.5 * 1000) log(0.6 * 1000) log(0.7 * 1000) log(0.8 * 1000) log(0.9 * 1000) log(1000) log(0.2 * 10000)],'YTickLabel',["","-1000","","","","","","","","","-100","","","","","","","","","-10","","","","","","","","","0","","","","","","","","","10","","","","","","","","","100","","","","","","","","","1000",""]);
    
    subplot(2,3,2)
    imagesc(PARL([5 3 2],[2 3 5],2))
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    %xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    %ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    title('Hampton','FontSize',12,'FontName','Arial')
    clim([0 1])
    
    subplot(2,3,3)
    imagesc(PARL([5 3 2],[2 3 5],3))
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    %xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    %ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    title('Griessinger','FontSize',12,'FontName','Arial')
    cb = colorbar();
    yl = ylabel(cb,['P_{' joueur '}(' MSNE ')'],'FontSize',12);
    clim([0 1])
    
    PARL = MSNEP2;
    joueur = 'P2';
    MSNE = 'A';

    subplot(2,3,4)
    imagesc(PARL([5 3 2],[2 3 5],1))
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    %title('Match Pen','FontSize',12,'FontName','Arial')
    clim([0 1])
    %colormap([colorgrad1;colorgrad2]);
    %caxis([-log(3000) log(3000)])
    %colorbar('FontSize',11,'YTick',[-log(0.2 * 10000) -log(1000) -log(0.9 * 1000) -log(0.8 * 1000) -log(0.7 * 1000) -log(0.6 * 1000) -log(0.5 * 1000) -log(0.4 * 1000) -log(0.3 * 1000) -log(0.2 * 1000) -log(100) -log(0.9 * 100) -log(0.8 * 100) -log(0.7 * 100) -log(0.6 * 100) -log(0.5 * 100) -log(0.4 * 100) -log(0.3 * 100) -log(0.2 * 100) -log(10) -log(0.9 * 10) -log(0.8 * 10) -log(0.7 * 10) -log(0.6 * 10) -log(0.5 * 10) -log(0.4 * 10) -log(0.3 * 10) -log(0.2 * 10) log(1) log(0.2 * 10) log(0.3 * 10) log(0.4 * 10) log(0.5 * 10) log(0.6 * 10) log(0.7 * 10) log(0.8 * 10) log(0.9 * 10) log(10) log(0.2 * 100) log(0.3 * 100) log(0.4 * 100) log(0.5 * 100) log(0.6 * 100) log(0.7 * 100) log(0.8 * 100) log(0.9 * 100) log(100) log(0.2 * 1000) log(0.3 * 1000) log(0.4 * 1000) log(0.5 * 1000) log(0.6 * 1000) log(0.7 * 1000) log(0.8 * 1000) log(0.9 * 1000) log(1000) log(0.2 * 10000)],'YTickLabel',["","-1000","","","","","","","","","-100","","","","","","","","","-10","","","","","","","","","0","","","","","","","","","10","","","","","","","","","100","","","","","","","","","1000",""]);
    
    subplot(2,3,5)
    imagesc(PARL([5 3 2],[2 3 5],2))
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    %ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    %title('Hampton','FontSize',12,'FontName','Arial')
    clim([0 1])
    
    subplot(2,3,6)
    imagesc(PARL([5 3 2],[2 3 5],3))
    axis square
    xticks([1 2 3])
    xticklabels(['  RL(0)';'Fict(1)';'Infl(2)'])
    yticks([1 2 3])
    yticklabels(['Infl(2)';'Fict(1)';'  RL(0)'])
    colorbar
    xlabel('SL Level Pl. 2','FontSize',12,'FontName','Arial')
    %ylabel('SL Level Pl. 1','FontSize',12,'FontName','Arial')
    %title('Griessinger','FontSize',12,'FontName','Arial')
    cb = colorbar();
    yl = ylabel(cb,['P_{' joueur '}(' MSNE ')'],'FontSize',12);
    clim([0 1])

    % Teobaldo's colorscale (from Turquoise to Pink)
    colorgrad1=colorGradient(TurquoiseP1,[1,1,1],10000); colorgrad2=colorGradient([1,1,1],PinkP1,10000);
    colormap([colorgrad1;colorgrad2]);
    
    %colorbar("Ticks",[0.01 0.992],"TickLabels",[0 1],"FontSize",18)
    % ax = gca(); 
    % yyaxis right
    % cb = colorbar(); 
    % yl = ylabel(cb,'Power (db)','FontSize',16);
    % yl.Position(1) = min(xlim(cb));
    % yl.VerticalAlignment = 'bottom';
    % ax.PositionConstraint = 'innerposition';
    % cb.Position(1) = cb.Position(1) + 0.05;
    
    %print('-bestfit','Griessinger2024matchPenny-FictFict','-dpdf')
end % end of if (plotMatrice)

% %% LOGSCALE FOR TEOBALDO'S SCRIPT PRODUCING THE ARTICLE FIGURES
% MatToPlotLog = MatToPlot; % Fig 1B (3x3 matrix for RL,Fict,Infl)
% MatToPlotBigLog = MatToPlotBig; % Fig 1C (11x11 matrix for Infl-lambda param)
% for iii=1:3
%     for jjj=1:3
%         if (MatToPlot(iii,jjj) > 0)
%             MatToPlotLog(iii,jjj) = log(MatToPlot(iii,jjj));
%         end
%         if (MatToPlot(iii,jjj) < 0)
%             MatToPlotLog(iii,jjj) = -1 * log(-1 * MatToPlot(iii,jjj));
%         end
%         if (MatToPlotBig(iii,jjj) > 0)
%             MatToPlotBigLog(iii,jjj) = log(MatToPlotBig(iii,jjj));
%         end
%         if (MatToPlotBig(iii,jjj) < 0)
%             MatToPlotBigLog(iii,jjj) = -1 * log(-1 * MatToPlotBig(iii,jjj));
%         end
%     end
% end
% for iii=4:11
%     for jjj=4:11
%         if (MatToPlotBig(iii,jjj) > 0)
%             MatToPlotBigLog(iii,jjj) = log(MatToPlotBig(iii,jjj));
%         end
%         if (MatToPlotBig(iii,jjj) < 0)
%             MatToPlotBigLog(iii,jjj) = -1 * log(-1 * MatToPlotBig(iii,jjj));
%         end
%     end
% end
