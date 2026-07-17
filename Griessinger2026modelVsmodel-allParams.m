% Griessinger2024 new figure Model X x Model Y
% This script simulates a pair of models against each other, with different
% parameter values, in 3 repeated strategic games with different payoffs
% matrices (Matching Pennies, Inspector Game of Hampton et al. 2008,
% Inspector Game of Griessinger et al. 2026)
% The pair of models is chosen from the list: Mixed Strategy called "Rand",
% Reinforcement Learning "RL", Fictitious, Influence, Devaine 2014's
% Infl-1. Each model is tested with 11 different values of a chosen
% parameter (e.g., alpha from 0, 0.1, .. to 1).
%
% INPUTS:
%     N.A.
%
% OUTPUTS:
%     simulation results stored in a series of matrices, which are for the
%     publication saved as e.g.,
%     Griessinger2026-MSNE-RandVsRL-1000expe.mat
%     The script plots several figures:
%     (1) The trial-by-trial evolution of P(A), for each parameter value,
%     so as to see whether the model converges to Mixed Strategy Nash
%     Equilibrium (MSNE). When the competing model is a Mixed Strategy player
%     (i.e., with a fixed probability of chosing A) playing Nash, either as
%     Player 1 or as Player 2, this enables to see how different models
%     (RL, Fictitious, Infl, etc.) behave when confronted to Nash,
%     depending on the role they play (P1 or P2). These figures are called
%     "Griessinger2026-MSNE-[GameName]-RandVs[ModelName]-[NbExp]expe.pdf"
%     (2) The script also shows the average Point-Diff, Win-Diff, MSNE of
%     P1, MSNE of P2 for each combination of parameters for this model
%     pair. These figures are called
%     "Griessinger2026-propMSNE-[Model1Name]Vs[Model2Name]-[NbExp]expe.pdf"
% 
%     created 30 May 2024
%     by Mehdi Khamassi
%     last modified 17 July 2026
%     by Mehdi Khamassi
%
%     correspondence: firstname (dot) lastname (at) upmc (dot) fr

%% CHOICE OF PAIR OF SIMULATED MODELS
mod1 = 1; % 1 Rand, 2 MFRL, 3 Fict, 4 Infl, 5 Devaine Infl-1
mod2 = 2; % 1 Rand, 2 MFRL, 3 Fict, 4 Infl, 5 Devaine Infl-1
payoffSign = 1; % (positive) 1 x payoffmatrix; (negative) -1 x payoffmatrix

%% initialize task parameters
plotHisto = false; % plot all intermediate histograms?
plotMatrice = true; % plot final matrix?
nTask = 3; % Matching Pennie, Hampton, Griessinger
nModel = 11; % nb of SL levels in Influence Model % 4
if (mod1 == 1) % for MixedStrat, we want to see Nash (33%)
    paramVal = [0.05 0.1 0.2 0.33 0.4 0.5 0.6 0.67 0.8 0.9 0.95];
else
    paramVal = [0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 0.95]; % beta: [0.01 0.05 0.1 0.2 0.3 0.4 0.5 0.65 0.8 1 1.5]; % lambda: [0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 0.95]; %alpha: [0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 0.92]; [0.005 0.01 0.02 0.03 0.04 0.05 0.06 0.07 0.08 0.09 0.095]; % [0.01 0.1 0.9 0.95]; % [0.89 0.9 0.91 0.92 0.93 0.94 0.95 0.96 0.97 0.98 0.99]; %
end
if (mod2 == 1) % for MixedStrat, we want to see Nash (33%)
    paramVal2 = [0.05 0.1 0.2 0.33 0.4 0.5 0.6 0.67 0.8 0.9 0.95];
else
    paramVal2 = [0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 0.95]; % default: [0.05 0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9 0.95]; % MSNE: [0.05 0.1 0.2 0.33 0.4 0.5 0.6 0.67 0.8 0.9 0.95]; %last used 2024: [0.0005 0.001 0.005 0.01 0.05 0.1 0.2 0.3 0.4 0.5 0.6];
end
nExpe = 1000; % nb of experiments
nTrial = 100; % trials within one experiment
probaInit = [1/2 1/2 1/3; 1/2 1/5 1/3]; % Matching Pennies, Hampton, Griessinger x (P1 P2)

%% initialize model parameters
% initialize Random model
probaA = 0.8;
probaB = 0.8;
% initialize QL models
alphaQ = [0.2 0.2];
betaQ = [10 10];
% initialize Fictitious models
alphaF = [0.3 0.3]; %[0.2 0.2]; % [0.8 0.8];
betaF = [10 10]; %betaF = [1 1]; %[0.25 0.25]; % [1 1]; 
% initialize Influence models
alphaI = [0.3 0.3];  %[0.3 0.3]; or [0.3 0.3];      [0.038 0.038]; % 
betaI = [10 10]; %betaI = [0.75 0.75]; %[0.65 0.65]; or [0.75 0.75];     [0.2 0.2];
% variable: kappaI = [0.0043 0.0043];  %[0.9 0.9]; or [0.0043 0.0043]; % 0.0043 0.05 0.95 Hampton: 0.0011 0.043
lambdaI = [0.043 0.043];  % lambdaI = [0.0043 0.0043] for beta = 0.75  %[0.9 0.9]; or [0.0043 0.0043]; % 0.0043 0.05 0.95 Hampton: 0.0011 0.043
% initialize Devaine 2014's Infl-1 model
epsilon = 10^-6; % "Normalization" parameter
alphaD = [0.25 0.25];  %[0.3 0.3]; or [0.3 0.3];      [0.038 0.038]; % 
betaD = [2.75 2.75]; % 2.75 or 3, for alpha 0.25; >=4 high max gains for both P1 and P2 %OLD: betaD = [0.75 0.75]; %[0.65 0.65]; or [0.75 0.75];     [0.2 0.2];
% variable: kappaD = [0.0043 0.0043];  %[0.9 0.9]; or [0.0043 0.0043]; % 0.0043 0.05 0.95 Hampton: 0.0011 0.043
lambdaD = [0.043 0.043];  %[0.9 0.9]; or [0.0043 0.0043]; % 0.0043 0.05 0.95 Hampton: 0.0011 0.043

%% LOGS FOR FIGURE PLOTS
% scorePerExpe = zeros(nModel,nModel,nExpe); % score per pair of models per expe
% winPerExpe = zeros(nModel,nModel,nExpe); % victories per pair of models per expe
% expe are: matching penny, hampton, griessinger
ptDiffPerExpe = zeros(nModel,nModel,nTask); % pt diff per pair of models per expee
winDiffPerExpe = zeros(nModel,nModel,nTask); % win diff per pair of models per expe
MSNEP1 = zeros(nModel,nModel,nTask); % MSNE of Player 1 per expe
MSNEP2 = zeros(nModel,nModel,nTask); % MSNE of Player 2 per expe
MSNEP1evo = zeros(nTask,nModel,nExpe,nTrial); % evolution of P1's proba(A or a)
MSNEP2evo = zeros(nTask,nModel,nExpe,nTrial); % evolution of P2's proba(A or a)

% Personalized Colors for Plots 
% Teobaldo's colorscale (from Turquoise to Pink)
TurquoiseP1 = [0.32 0.62 0.55]; TurquoiseP2 = [0.48 0.72 0.68]; PinkP1 = [0.87    0.57    0.87]; PinkP2= [0.92 0.7 0.92]; GreenP = [116/255, 192/255, 106/255]; BlueP = [120/255, 164/255, 195/255]; RedP = [238/255, 102/255, 111/255]; VioletP = [0.73    0.63    0.90];  BlackP = [0.33 0.33 0.33]; GreyP= [0.66, 0.66, 0.66]; OrangeP = [0.95    0.70    0.20];

%% run experiments
for model1 = 1:nModel
    % setting the SL level of the Model 1
    switch (mod1)
        case 1 % Rand
            probaA = paramVal(model1); let1 = 'p1';
        case 2 % QL
            alphaQ(1) = paramVal(model1); let1 = 'A';
        case 3 % Fictitious
            alphaF(1) = paramVal(model1); let1 = 'A';
        case 4 % Influence
            lambdaI(1) = paramVal(model1); let1 = 'L'; kappaI(1) = lambdaI(1) / betaI(1);
        case 5 % Devaine 2014's Infl-1
            lambdaD(1) = paramVal(model1); let1 = 'L'; kappaD(1) = lambdaD(1) / betaD(1);
    end
    
    for model2 = 1:nModel
        % setting the SL level of the Model 2
        switch (mod2)
            case 1 % Rand
                probaB = paramVal2(model2); let2 = 'p1';
            case 2 % QL
                alphaQ(2) = paramVal2(model2); let2 = 'A';
            case 3 % Fictitious
                alphaF(2) = paramVal2(model2); let2 = 'A';
            case 4 % Influence
                lambdaI(2) = paramVal2(model2); let2 = 'L'; kappaI(2) = lambdaI(2) / betaI(2);
            case 5 % Devaine 2014's Infl-1
                lambdaD(2) = paramVal2(model2); let2 = 'L'; kappaD(2) = lambdaD(2) / betaD(2);
        end

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        %% simulating the Matching Pennies task
        idExpe = 1;
        % and storing the point difference between players
        choiceToPoints = zeros(2,2,2);
        choiceToPoints(:,:,1) = [-50 50; 50 -50];
        choiceToPoints(:,:,2) = [50 -50; -50 50];
        choiceToPoints = payoffSign * choiceToPoints;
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
            pstar = probaInit(1,1);
            qstar = probaInit(2,1);

            % store all choices per expe
            allChoices = zeros(nTrial,2); % nb choices of A|a per Expe by Player 1 (employee) & 2 (employer)
            allPs = zeros(nTrial,4); % storing the sequence of P1s and P2s

            for n=1:nTrial
                % player 1 choice
                switch (mod1)
                    case 1 % Rand
                        choices(1) = drand01([probaA (1-probaA)]);
                    case 2 % QL
                        [choices(1), probaRL] = valueBasedDecision(Q1, 'softmax', betaQ(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 6) % Nash at 50%
                                MSNEP1evo(1,model1,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod2 == 2) % Player 2 : MFRL
                            if (model2 == 9)
                                MSNEP1evo(1,model1,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 11
                                MSNEP1evo(1,model1,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1) % previous 11
                                MSNEP1evo(1,model1,expe,n) = probaRL(1); 
                            end
                        end
                    case 3 % Fictitious
                        [choices(1), proba1] = valueBasedDecision([(1-2*P1(1)) (2*P1(1)-1)], 'softmax', betaF(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 6) % Nash at 50%
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 11
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1) % previous 11
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                    case 4 % Influence
                        [choices(1), proba1] = valueBasedDecision([(1-2*I1(1)) (2*I1(1)-1)], 'softmax', betaI(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 6) % Nash at 50%
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 11
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1) % previous 11
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                    case 5 % Devaine 2014's Infl-1
                        [choices(1), proba1] = valueBasedDecision([(1-2*qstar) (2*qstar-1)], 'softmax', betaD(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 6) % Nash at 50%
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 11
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1) % previous 11
                                MSNEP1evo(1,model1,expe,n) = proba1(1); 
                            end
                        end
                end
                % player 2 choice
                switch (mod2)
                    case 1 % Rand
                        choices(2) = drand01([probaB (1-probaB)]);
                    case 2 % QL
                        [choices(2), probaRL] = valueBasedDecision(Q2, 'softmax', betaQ(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 6) % Nash at 50%
                                MSNEP2evo(1,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 2) % Player 1 : MFRL
                            if (model1 == 9)
                                MSNEP2evo(1,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 11)
                                MSNEP2evo(1,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 11)
                                MSNEP2evo(1,model2,expe,n) = probaRL(1); 
                            end
                        end
                    case 3 % Fictitious
                        [choices(2), proba1] = valueBasedDecision([(2*P2(1)-1) (1-2*P2(1))], 'softmax', betaF(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 6) % Nash at 50%
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 11)
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 11)
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                    case 4 % Influence
                        [choices(2), proba1] = valueBasedDecision([(2*I2(1)-1) (1-2*I2(1))], 'softmax', betaI(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 6) % Nash at 50%
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 11)
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 11)
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                    case 5 % Devaine 2014's Infl-1
                        [choices(2), proba1] = valueBasedDecision([(2*pstar-1) (1-2*pstar)], 'softmax', betaD(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 6) % Nash at 50%
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 11)
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 11)
                                MSNEP2evo(1,model2,expe,n) = proba1(1); 
                            end
                        end
                end

                % storing the choices of the trial
                allChoices(n,:) = [choices(1) choices(2)];

                % computing the pay-off
                payoff = reshape(choiceToPoints(choices(1),choices(2),:),1,2);
                wins(expe,:) = wins(expe,:) + (payoff+50)/100;
                points(expe,:) = points(expe,:) + payoff;

                % player 1 learns
                switch (mod1)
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
                % player 2 learns
                switch (mod2)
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
            xlabel('nb of points per experiment','FontSize',12,'FontName','Arial')
            ylabel('nb of experiments','FontSize',12,'FontName','Arial')
            titre = ['Match SL ' num2str(model1) ' x SL ' num2str(model2)];
            title(titre,'FontSize',12,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',12,'FontName','Arial')
            axis square
            %print('-bestfit','Griessinger2024matchPenny-FictFict','-dpdf')
            
            % plot histogram of wins
            subplot(2,3,4)
            hist(wins)
            xlabel('nb of victories per experiment','FontSize',12,'FontName','Arial')
            ylabel('nb of experiments','FontSize',12,'FontName','Arial')
            title(titre,'FontSize',12,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',12,'FontName','Arial')
            axis square

            % plotting evolution of action probabilities in Fictitious model
            figure,plot(allPs)
            hold on
            plot((mean(allPs(:,1:2)')),'-k')
            plot((mean(allPs(:,3:4)')),'--k')
            legend('P1(1)','P1(2)','P2(1)','P2(2)','mean(P1)','mean(P2)')

            % plotting evolution of action probabilities in Influence model
            figure,plot(allPs)
            hold on
            plot((mean(allPs(:,1:2)')),'-k')
            plot((mean(allPs(:,3:4)')),'--k')
            legend('I1(1)','I1(2)','I2(1)','I2(2)','mean(I1)','mean(I2)')

            % plotting evolution of action probabilities in Devaine Infl-1 model
            figure,plot(allPs)
            hold on
            plot((mean(allPs(:,1:2)')),'-k')
            plot((mean(allPs(:,3:4)')),'--k')
            legend('D1(1)','D1(2)','D2(1)','D2(2)','mean(D1)','mean(D2)')
        end % end of if (plotHistot)

        if (model1 >= 6)
            deboggage = 1;
        end

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        %% simulating the Hampton task
        idExpe = 2;
        % and storing the point difference between players
        choiceToPoints = zeros(2,2,2);
        choiceToPoints(:,:,1) = [0 50; 50 0];
        choiceToPoints(:,:,2) = [100 0; 0 25];
        choiceToPoints = payoffSign * choiceToPoints;
        points = zeros(nExpe,2); % pts earned by Player 1 (employee) & 2 (employer)
        wins = zeros(nExpe,2); % victories by Player 1 (employee) & 2 (employer)
        pA = zeros(nExpe,2); % proportion of A|a choice by Player 1 (employee) & 2 (employer)

        for expe = 1:nExpe

            % initialize QL models
            Q1 = zeros(1,2);
            Q2 = zeros(1,2);
        
            % initialize Fictitious models
            P1 = probaInit(1,2) * ones(1,2);
            P2 = probaInit(2,2) * ones(1,2);

            % initialize Influence models
            I1 = probaInit(1,2) * ones(1,2);
            I2 = probaInit(2,2) * ones(1,2);

            % initialize Devaine 2014's Infl-1 model
            pstar = probaInit(1,2);
            qstar = probaInit(2,2);

            % store all choices per expe
            allChoices = zeros(nTrial,2); % nb choices of A|a per Expe by Player 1 (employee) & 2 (employer)
            allPs = zeros(nTrial,4); % storing the sequence of P1s and P2s

            for n=1:nTrial
                % player 1 choice
                switch (mod1)
                    case 1 % Rand
                        choices(1) = drand01([probaA (1-probaA)]);
                    case 2 % QL
                        [choices(1), probaRL] = valueBasedDecision(Q1, 'softmax', betaQ(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 6) % Nash at 50%
                                MSNEP1evo(2,model1,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod2 == 2) % Player 2 : MFRL
                            if (model2 == 9)
                                MSNEP1evo(2,model1,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 11
                                MSNEP1evo(2,model1,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1)
                                MSNEP1evo(2,model1,expe,n) = probaRL(1); 
                            end
                        end
                    case 3 % Fictitious
                        [choices(1), proba1] = valueBasedDecision([(1-P1(1)) P1(1)], 'softmax', betaF(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 6) % Nash at 50%
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 11
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1)
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                    case 4 % Influence
                        [choices(1), proba1] = valueBasedDecision([(1-I1(1)) I1(1)], 'softmax', betaI(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 6) % Nash at 50%
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 11
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1)
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                    case 5 % Devaine 2014's Infl-1
                        [choices(1), proba1] = valueBasedDecision([(1-qstar) qstar], 'softmax', betaD(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 6) % Nash at 50%
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 11
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1)
                                MSNEP1evo(2,model1,expe,n) = proba1(1); 
                            end
                        end
                end
                % player 2 choice
                switch (mod2)
                    case 1 % Rand
                        choices(2) = drand01([probaB (1-probaB)]);
                    case 2 % QL
                        [choices(2), probaRL] = valueBasedDecision(Q2, 'softmax', betaQ(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 3) % Nash at 20%
                                MSNEP2evo(2,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 2) % Player 1 : MFRL
                            if (model1 == 9)
                                MSNEP2evo(2,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 1)
                                MSNEP2evo(2,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 1)
                                MSNEP2evo(2,model2,expe,n) = probaRL(1); 
                            end
                        end
                    case 3 % Fictitious
                        [choices(2), proba1] = valueBasedDecision([4*P2(1) (1-P2(1))], 'softmax', betaF(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 3) % Nash at 20%
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 1)
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 1)
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                    case 4 % Influence
                        [choices(2), proba1] = valueBasedDecision([4*I2(1) (1-I2(1))], 'softmax', betaI(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 3) % Nash at 20%
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 1)
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 1)
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                    case 5 % Devaine 2014's Infl-1
                        [choices(2), proba1] = valueBasedDecision([4*pstar (1-pstar)], 'softmax', betaD(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 3) % Nash at 20%
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 11)
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 1)
                                MSNEP2evo(2,model2,expe,n) = proba1(1); 
                            end
                        end
                end

                % storing the choices of the trial
                allChoices(n,:) = [choices(1) choices(2)];

                % computing the pay-off
                payoff = reshape(choiceToPoints(choices(1),choices(2),:),1,2);
                wins(expe,:) = wins(expe,:) + payoff/max(payoff);
                points(expe,:) = points(expe,:) + payoff;

                % player 1 learns
                switch (mod1)
                    case 2 % QL
                        Q1(choices(1)) = Q1(choices(1)) + alphaQ(1) * (payoff(1) - Q1(choices(1)));
                    case 3 % Fictitious
                        P1(choices(2)) = P1(choices(2)) + alphaF(1) * (1 - P1(choices(2)));
                        P1(3-choices(2)) = P1(3-choices(2)) + alphaF(1) * (0 - P1(3-choices(2)));
                        allPs(n,1:2) = P1;
                    case 4 % Influence
                        % SECOND-ORDER TERM
                        % Proba with which I estimate that the opponent estimates that I would work
                        pstarstar = 1/5 - log((1 - I1(1)) / I1(1)) / (5 * betaI(1));
                        % first term is 1/5 (Hill et al. 2017) instead of
                        % 4/5 (Hampton et al. 2008); also verified by inverting
                        % Hampton's Eq.5 in Suppl. Info.
                        % NORMALIZATION
                        if pstarstar < epsilon ; pstarstar = epsilon; elseif pstarstar > (1-epsilon); pstarstar = (1-epsilon); end
                        % UPDATING ESTIMATE OF OPPONENT CHOICE PROBA
                        if (choices(1) == 1) % I have worked
                            I1(choices(2)) = I1(choices(2)) + alphaI(1) * (1 - I1(choices(2))) + 5 * kappaI(1) * betaI(1) * I1(choices(2)) * (1 - I1(choices(2))) * (1 - pstarstar);
                            I1(3-choices(2)) = I1(3-choices(2)) + alphaI(1) * (0 - I1(3-choices(2))) + 5 * kappaI(1) * betaI(1) * I1(3-choices(2)) * (1 - I1(3-choices(2))) * (1 - pstarstar);
                        else % I have shirked
                            I1(choices(2)) = I1(choices(2)) + alphaI(1) * (1 - I1(choices(2))) + 5 * kappaI(1) * betaI(1) * I1(choices(2)) * (1 - I1(choices(2))) * (0 - pstarstar);
                            I1(3-choices(2)) = I1(3-choices(2)) + alphaI(1) * (0 - I1(3-choices(2))) + 5 * kappaI(1) * betaI(1) * I1(3-choices(2)) * (1 - I1(3-choices(2))) * (0 - pstarstar);
                        end
                        % NORMALIZATION 1 (TEOBALDO'S)
                        if I1(1) < epsilon; I1(1) = epsilon; elseif I1(1) > (1-epsilon); I1(1) = (1-epsilon); end
                        if I1(2) < epsilon; I1(2) = epsilon; elseif I1(2) > (1-epsilon); I1(2) = (1-epsilon); end
                        % NORMALIZATION
                        I1 = I1 / sum(I1);
                        % STORING THE LOGS
                        allPs(n,1:2) = I1;
                    case 5 % Devaine 2014's Infl-1
                        % a) 2nd Order Update : estimation of the own's action proba as estimated by the opponent through a fictitious play (inferred probabilities that the opponent has of the subject) : such second order beliefs are inferred by the agent directly from the inferred opponent?s strategy by inverting the inferred probabilities of the opponent?s actions estimated with it's APE update
                        pstarstar = 1/5 - ((1 / (5 * betaD(1))) * log((1 - qstar) / qstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
                        % NORMALIZATION
                        if pstarstar < epsilon ; pstarstar = epsilon; elseif pstarstar > (1-epsilon); pstarstar = (1-epsilon); end
                        % b) 1st Order Update : Opponent had seen an action from the subject (the one that maximize her gain depending on her own move) therefore :
                        if (choices(1) == 1) % I have worked
                            qstar = qstar + alphaD(1) * (mod(choices(2),2) - qstar) + 5 * kappaD(1) * betaD(1) * qstar * (1 - qstar) * (1 - pstarstar);
                        else % I have shirked
                            qstar = qstar + alphaD(1) * (mod(choices(2),2) - qstar) + 5 * kappaD(1) * betaD(1) * qstar * (1 - qstar) * (0 - pstarstar);
                        end
                        % NORMALIZATION (TEOBALDO'S)
                        if qstar < epsilon; qstar = epsilon; elseif qstar > (1-epsilon); qstar = (1-epsilon); end
                        % STORING THE LOGS
                        allPs(n,1:2) = [qstar (1-qstar)];
                end
                % player 2 learns
                switch (mod2)
                    case 2 % QL
                        Q2(choices(2)) = Q2(choices(2)) + alphaQ(2) * (payoff(2) - Q2(choices(2)));
                    case 3 % Fictitious
                        P2(choices(1)) = P2(choices(1)) + alphaF(2) * (1 - P2(choices(1)));
                        P2(3-choices(1)) = P2(3-choices(1)) + alphaF(2) * (0 - P2(3-choices(1)));
                        allPs(n,3:4) = P2;
                    case 4 % Influence
                        % SECOND-ORDER TERM
                        % Proba with which I estimate that the opponent estimates that I would work
                        qstarstar = 1/2 + log((1 - I2(1)) / I2(1)) / (6 * betaI(2));
                        % corrected from Hampton's Eq.5 in Suppl. Info.
                        % NORMALIZATION
                        if qstarstar < epsilon ; qstarstar = epsilon; elseif qstarstar > (1-epsilon); qstarstar = (1-epsilon); end
                        % UPDATING ESTIMATE OF OPPONENT CHOICE PROBA
                        if (choices(2) == 1) % I have not inspected
                            I2(choices(1)) = I2(choices(1)) + alphaI(2) * (1 - I2(choices(1))) - 6 * kappaI(2) * betaI(2) * I2(choices(1)) * (1 - I2(choices(1))) * (1 - qstarstar);
                            I2(3-choices(1)) = I2(3-choices(1)) + alphaI(2) * (0 - I2(3-choices(1))) - 6 * kappaI(2) * betaI(2) * I2(3-choices(1)) * (1 - I2(3-choices(1))) * (1 - qstarstar);
                        else % I have inspected
                            I2(choices(1)) = I2(choices(1)) + alphaI(2) * (1 - I2(choices(1))) - 6 * kappaI(2) * betaI(2) * I2(choices(1)) * (1 - I2(choices(1))) * (0 - qstarstar);
                            I2(3-choices(1)) = I2(3-choices(1)) + alphaI(2) * (0 - I2(3-choices(1))) - 6 * kappaI(2) * betaI(2) * I2(3-choices(1)) * (1 - I2(3-choices(1))) * (0 - qstarstar);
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
                        qstarstar = 1/2 + ((1 / (6 * betaI(2))) * log((1 - pstar) / pstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
                        % NORMALIZATION
                        if qstarstar < epsilon ; qstarstar = epsilon; elseif qstarstar > (1-epsilon); qstarstar = (1-epsilon); end
                        % b) 1st Order Update : Opponent had seen an action from the subject (the one that maximize her gain depending on her own move) therefore :
                        if (choices(2) == 1) % I have not inspected
                            pstar = pstar + alphaD(2) * (mod(choices(1),2) - pstar) - 6 * kappaD(2) * betaD(2) * pstar * (1 - pstar) * (1 - qstarstar);
                        else % I have inspected
                            pstar = pstar + alphaD(2) * (mod(choices(1),2) - pstar) - 6 * kappaD(2) * betaD(2) * pstar * (1 - pstar) * (0 - qstarstar);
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
            subplot(2,3,2)
            hist(points)
            xlabel('nb of points per experiment','FontSize',12,'FontName','Arial')
            ylabel('nb of experiments','FontSize',12,'FontName','Arial')
            titre = ['Hampt SL ' num2str(model1) ' x SL ' num2str(model2)];
            title(titre,'FontSize',12,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',12,'FontName','Arial')
            axis square
            %print('-bestfit','Griessinger2024hampton-FictFict','-dpdf')
            
            % plot histogram of wins
            subplot(2,3,5)
            hist(wins)
            xlabel('nb of victories per experiment','FontSize',12,'FontName','Arial')
            ylabel('nb of experiments','FontSize',12,'FontName','Arial')
            title(titre,'FontSize',12,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',12,'FontName','Arial')
            axis square
        end % end of if (plotHistot)

        if (model1 >= 6)
            deboggage = 1;
        end

        %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
        %% simulating the Griessinger task
        idExpe = 3;
        % and storing the point difference between players
        choiceToPoints = zeros(2,2,2);
        choiceToPoints(:,:,1) = [0 50; 100 0];
        choiceToPoints(:,:,2) = [100 0; 0 50];
        choiceToPoints = payoffSign * choiceToPoints;
        points = zeros(nExpe,2); % pts earned by Player 1 (employee) & 2 (employer)
        wins = zeros(nExpe,2); % victories by Player 1 (employee) & 2 (employer)
        pA = zeros(nExpe,2); % proportion of A|a choice by Player 1 (employee) & 2 (employer)
        allQs = zeros(nExpe,nTrial,2); % we store Q-values to plot them afterwards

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
                % player 1 choice
                switch (mod1)
                    case 1 % Rand
                        choices(1) = drand01([probaA (1-probaA)]);
                    case 2 % QL
                        [choices(1), probaRL] = valueBasedDecision(Q1, 'softmax', betaQ(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 4)
                                MSNEP1evo(3,model1,expe,n) = probaRL(1);
                            end
                        end
                        if (mod2 == 2) % Player 2 : MFRL
                            if (model2 == 9)
                                MSNEP1evo(3,model1,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 10
                                MSNEP1evo(3,model1,expe,n) = probaRL(1);
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1)
                                MSNEP1evo(3,model1,expe,n) = probaRL(1); 
                            end
                        end
                        allQs(expe,n,:) = Q1;
                    case 3 % Fictitious
                        [choices(1), probaRL] = valueBasedDecision([(1-P1(1)) 2*P1(1)], 'softmax', betaF(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 4)
                                MSNEP1evo(3,model1,expe,n) = probaRL(1);
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 10
                                MSNEP1evo(3,model1,expe,n) = probaRL(1);
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1)
                                MSNEP1evo(3,model1,expe,n) = probaRL(1); 
                            end
                        end
                    case 4 % Influence
                        [choices(1), probaRL] = valueBasedDecision([(1-I1(1)) 2*I1(1)], 'softmax', betaI(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 4)
                                MSNEP1evo(3,model1,expe,n) = probaRL(1);
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1) % previous 10
                                MSNEP1evo(3,model1,expe,n) = probaRL(1);
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1)
                                MSNEP1evo(3,model1,expe,n) = probaRL(1); 
                            end
                        end
                    case 5 % Devaine 2014's Infl-1
                        [choices(1), proba1] = valueBasedDecision([(1-qstar) 2*qstar], 'softmax', betaD(1), 0);
                        % STORING THE LOGS
                        if (mod2 == 1) % Player 2 : Rand
                            if (model2 == 4)
                                MSNEP1evo(3,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 4) % Player 2 : Infl
                            if (model2 == 1)
                                MSNEP1evo(3,model1,expe,n) = proba1(1); 
                            end
                        end
                        if (mod2 == 5) % Player 2 : Devaine's Infl-1
                            if (model2 == 1)
                                MSNEP1evo(3,model1,expe,n) = proba1(1); 
                            end
                        end
                end
                % player 2 choice
                switch (mod2)
                    case 1 % Rand
                        choices(2) = drand01([probaB (1-probaB)]);
                    case 2 % QL
                        [choices(2), probaRL] = valueBasedDecision(Q2, 'softmax', betaQ(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 4) % Nash at 33%
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 2) % Player 1 : MFRL
                            if (model1 == 9)
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 1)
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 1)
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                        allQs(expe,n,:) = Q2;
                    case 3 % Fictitious
                        [choices(2), probaRL] = valueBasedDecision([2*P2(1) (1-P2(1))], 'softmax', betaF(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 4) % Nash at 33%
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 1)
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 1)
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                    case 4 % Influence
                        [choices(2), probaRL] = valueBasedDecision([2*I2(1) (1-I2(1))], 'softmax', betaI(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 4) % Nash at 33%
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 1)
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 1)
                                MSNEP2evo(3,model2,expe,n) = probaRL(1); 
                            end
                        end
                    case 5 % Devaine 2014's Infl-1
                        % adapted (2026) from Teobaldo's code
                        [choices(2), proba1] = valueBasedDecision([2*pstar (1-pstar)], 'softmax', betaD(2), 0);
                        % STORING THE LOGS
                        if (mod1 == 1) % Player 1 : Rand
                            if (model1 == 4) % Nash at 33%
                                MSNEP2evo(3,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 4) % Player 1 : Infl
                            if (model1 == 1)
                                MSNEP2evo(3,model2,expe,n) = proba1(1); 
                            end
                        end
                        if (mod1 == 5) % Player 1 : Devaine's Infl-1
                            if (model1 == 1)
                                MSNEP2evo(3,model2,expe,n) = proba1(1); 
                            end
                        end
                end

                % storing the choices of the trial
                allChoices(n,:) = [choices(1) choices(2)];

                % computing the pay-off
                payoff = reshape(choiceToPoints(choices(1),choices(2),:),1,2);
                wins(expe,:) = wins(expe,:) + payoff/max(payoff);
                points(expe,:) = points(expe,:) + payoff;
                
                % player 1 learns
                switch (mod1)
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
                        pstarstar= 1/3 - ((1 / (3 * betaD(1))) * log((1 - qstar) / qstar)); % [p**(t)] in Hampton's equations; qstar in Teobaldo's code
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
                % player 2 learns
                switch (mod2)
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
            xlabel('nb of points per experiment','FontSize',12,'FontName','Arial')
            ylabel('nb of experiments','FontSize',12,'FontName','Arial')
            titre = ['Gries SL ' num2str(model1) ' x SL ' num2str(model2)];
            title(titre,'FontSize',12,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',12,'FontName','Arial')
            axis square
            %print('-bestfit','Griessinger2024griessinger-FictFict','-dpdf')
            
            % plot histogram of wins
            subplot(2,3,6)
            hist(wins)
            xlabel('nb of victories per experiment','FontSize',12,'FontName','Arial')
            ylabel('nb of experiments','FontSize',12,'FontName','Arial')
            title(titre,'FontSize',12,'FontName','Arial')
            legend('Player 1','Player 2','FontSize',12,'FontName','Arial')
            axis square
            set(gcf,'position',[22,170,1156,632])
        end % end of if (plotHistot)

        if (model1 >= 6)
            deboggage = 1;
        end
    end % end of loop over model 2
end % end of loop over model 1

%FINISH = 1
%scorePerExpe

% %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% % MATRIX FIGURE MATCHING HAMPTON GRIESSINGER
% switch (mod1)
%     case 1 % Rand
%         titm1 = 'Mixed Strat.'; let1 = 'p(a)';
%     case 2 % QL
%         titm1 = 'RL'; let1 = 'alpha';
%     case 3 % Fictitious
%         titm1 = 'Fict';
%     case 4 % Influence
%         titm1 = 'Infl';
% end
% switch (mod2)
%     case 1 % Rand
%         titm2 = 'Mixed'; let2 = 'p(A)';
%     case 2 % QL
%         titm2 = 'RL'; let2 = 'alpha';
%     case 3 % Fictitious
%         titm2 = 'Fict';
%     case 4 % Influence
%         titm2 = 'Infl';
% end
% if (plotMatrice)
%     % % pt diff per pair of models
%     figure
%     subplot(2,3,1)
%     imagesc(ptDiffPerExpe(end:-1:1,:,1))
%     axis square
%     xticks([1 3.5 6 8.5 11])
%     yticklabels([1 0.75 0.5 0.25 0])
%     yticks([1 3.5 6 8.5 11])
%     xticklabels([0 0.25 0.5 0.75 1])
%     colorbar
%     ylabel([titm1 ' (' let1 ') Pl. 1'],'FontSize',12,'FontName','Arial')
%     title('Match Pen','FontSize',12,'FontName','Arial')
% 
%     subplot(2,3,2)
%     imagesc(ptDiffPerExpe(end:-1:1,:,2))
%     axis square
%     xticks([1 3.5 6 8.5 11])
%     yticklabels([1 0.75 0.5 0.25 0])
%     yticks([1 3.5 6 8.5 11])
%     xticklabels([0 0.25 0.5 0.75 1])
%     colorbar
%     title('Hampton','FontSize',12,'FontName','Arial')
% 
%     subplot(2,3,3)
%     imagesc(ptDiffPerExpe(end:-1:1,:,3))
%     axis square
%     xticks([1 3.5 6 8.5 11])
%     yticklabels([1 0.75 0.5 0.25 0])
%     yticks([1 3.5 6 8.5 11])
%     xticklabels([0 0.25 0.5 0.75 1])
%     colorbar
%     title('Griessinger','FontSize',12,'FontName','Arial')
%     cb = colorbar(); 
%     yl = ylabel(cb,'Point Diff.','FontSize',12);
% 
% 
%     subplot(2,3,4)
%     imagesc(winDiffPerExpe(end:-1:1,:,1))
%     axis square
%     xticks([1 3.5 6 8.5 11])
%     yticklabels([1 0.75 0.5 0.25 0])
%     yticks([1 3.5 6 8.5 11])
%     xticklabels([0 0.25 0.5 0.75 1])
%     colorbar
%     xlabel([titm2 ' (' let2 ') Pl. 2'],'FontSize',12,'FontName','Arial')
%     ylabel([titm1 ' (' let1 ') Pl. 1'],'FontSize',12,'FontName','Arial')
% 
%     subplot(2,3,5)
%     imagesc(winDiffPerExpe(end:-1:1,:,2))
%     axis square
%     xticks([1 3.5 6 8.5 11])
%     yticklabels([1 0.75 0.5 0.25 0])
%     yticks([1 3.5 6 8.5 11])
%     xticklabels([0 0.25 0.5 0.75 1])
%     colorbar
%     xlabel([titm2 ' (' let2 ') Pl. 2'],'FontSize',12,'FontName','Arial')
% 
%     subplot(2,3,6)
%     imagesc(winDiffPerExpe(end:-1:1,:,3))
%     axis square
%     xticks([1 3.5 6 8.5 11])
%     yticklabels([1 0.75 0.5 0.25 0])
%     yticks([1 3.5 6 8.5 11])
%     xticklabels([0 0.25 0.5 0.75 1])
%     colorbar
%     xlabel([titm2 ' (' let2 ') Pl. 2'],'FontSize',12,'FontName','Arial')
%     cb = colorbar(); 
%     yl = ylabel(cb,'Win Diff.','FontSize',12);
%     set(gcf,'position',[200,200,1400,700])
% 
%     %colorbar("Ticks",[0.01 0.992],"TickLabels",[0 1],"FontSize",12)
%     % ax = gca(); 
%     % yyaxis right
%     % cb = colorbar(); 
%     % yl = ylabel(cb,'Wins','FontSize',12);
%     % axis([-1000 1000])
% 
%     % yl.Position(1) = min(xlim(cb));
%     % yl.VerticalAlignment = 'bottom';
%     % ax.PositionConstraint = 'innerposition';
%     % cb.Position(1) = cb.Position(1) + 0.05;
% 
%     %print('-bestfit','Griessinger2024matchPenny-FictFict','-dpdf')
% end % end of if (plotMatrice)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% NEW FIGURES 2026 TO ANSWER REVIE#3
%%%%%%%%%%%%%%%%
% MATRIX FIGURES
switch (mod1)
    case 1 % Rand
        titm1 = 'MS'; let1 = 'p(a)';
        verthoriz = 2; % 1 for vertical MSNE line; 2 for horizontal MSNE line
        if (mod2 == 1) % Player 2 : Rand, thus no RL Player
            PARL = MSNEP1;
            nomParam = 'proba';
            MSNE = 'a';
            joueur = 'P1';
            titconv = 'Rand';
        end
    case 2 % QL
        titm1 = 'RL'; let1 = 'alpha';
        PARL = MSNEP1;
        MSNE = 'a';
        joueur = 'P1';
        titconv = 'RL';
        nomParam = 'alpha';
    case 3 % Fictitious
        titm1 = 'Fict';
        nomParam = 'alpha';
        if (mod2 == 1) % Player 2 : Rand, thus no RL Player
            PARL = MSNEP1;
            joueur = 'P1';
            MSNE = 'a';
            titconv = 'Fict';
        end
    case 4 % Influence
        titm1 = 'Infl'
        nomParam = 'lambda';
        if (mod2 == 1) % Player 2 : Rand, thus no RL Player
            PARL = MSNEP1;
            joueur = 'P1';
            MSNE = 'a';
            titconv = 'Infl';
        else
            PARL = MSNEP2;
            joueur = 'P2';
            MSNE = 'A';
            titconv = 'Infl';
        end
    case 5 % Devaine's Infl-1
        titm1 = 'Infl-1'
        nomParam = 'lambda';
        if (mod2 == 1) % Player 2 : Rand, thus no RL Player
            PARL = MSNEP1;
            joueur = 'P1';
            MSNE = 'a';
            titconv = 'Dev';
        else
            if (mod2 == 5) % Player 2 : Devaine's Infl-1
                PARL = MSNEP1;
                joueur = 'P1';
                MSNE = 'a';
                titconv = 'Dev';
            else
                PARL = MSNEP2;
                joueur = 'P2';
                MSNE = 'A';
                titconv = 'Dev';
            end
        end
end
switch (mod2)
    case 1 % Rand
        titm2 = 'MS'; let2 = 'p(A)';
        verthoriz = 1; % 1 for vertical MSNE line; 2 for horizontal MSNE line
        if (mod1 == 1) % Player 1 : Rand, thus no RL Player
            PARL = MSNEP2;
            MSNE = 'A';
            joueur = 'P2';
            titconv = 'Rand';
            nomParam = 'proba';
        end
    case 2 % QL
        titm2 = 'RL'; let2 = 'alpha';
        PARL = MSNEP2;
        joueur = 'P2';
        MSNE = 'A';
        titconv = 'RL';
        nomParam = 'alpha';
    case 3 % Fictitious
        titm2 = 'Fict';
        nomParam = 'alpha';
        if (mod1 == 1) % Player 1 : Rand, thus no RL Player
            PARL = MSNEP2;
            joueur = 'P2';
            MSNE = 'A';
            titconv = 'Fict';
        end
    case 4 % Influence
        titm2 = 'Infl'
        nomParam = 'lambda';
        if (mod1 == 1) % Player 1 : Rand, thus no RL Player
            PARL = MSNEP2;
            joueur = 'P2';
            MSNE = 'A';
            titconv = 'Infl';
        else
            PARL = MSNEP1;
            joueur = 'P1';
            MSNE = 'a';
            titconv = 'Infl';
        end
    case 5 % Devaine's Infl-1
        titm2 = 'Infl-1'
        nomParam = 'lambda';
        if (mod1 == 1) % Player 1 : Rand, thus no RL Player
            PARL = MSNEP2;
            joueur = 'P2';
            MSNE = 'A';
            titconv = 'Dev';
        else
            if (mod1 == 5) % Player 1 : Devaine's Infl-1
                PARL = MSNEP2;
                joueur = 'P2';
                MSNE = 'A';
                titconv = 'Dev';
            else
                PARL = MSNEP1;
                joueur = 'P1';
                MSNE = 'a';
                titconv = 'Dev';
            end
        end
end
if (plotMatrice)
    % % pt diff per pair of models
    %frm = figure('units','normalized','outerposition',[0 0 1 1]); set(frm,'color','w'); ColorSetPS= [RedP;GreenP;RedP;GreenP]; ColorSetPO= [PinkP1;PinkP1;TurquoiseP1;TurquoiseP1];
    %frm = figure('units','normalized'); set(frm,'color','w'); ColorSetPS= [RedP;GreenP;RedP;GreenP]; ColorSetPO= [PinkP1;PinkP1;TurquoiseP1;TurquoiseP1];
    figure
    % Match Pen : PtDiff
    subplot(3,3,1)
    imagesc(ptDiffPerExpe(end:-1:1,:,1))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 6; % 0.5;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 6; % 0.5;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
    end
    cb = colorbar();
    %yl = ylabel(cb,'Point Diff.','FontSize',12);
    ylabel([titm1 ' (' let1 ') Pl. 1'],'FontSize',10,'FontName','Arial')
    title('Matching Pennies','FontSize',12,'FontName','Arial')
    
    % Hampton : PtDiff
    subplot(3,3,2)
    imagesc(ptDiffPerExpe(end:-1:1,:,2))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 6; % 0.5;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 9; % 0.8;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
    end
    cb = colorbar();
    %yl = ylabel(cb,'Point Diff.','FontSize',12);
    %ylabel([titm1 ' (' let1 ') Pl. 1'],'FontSize',12,'FontName','Arial')
    title('Hampton','FontSize',12,'FontName','Arial')
    
    % Griessinger : PtDiff
    subplot(3,3,3)
    imagesc(ptDiffPerExpe(end:-1:1,:,3))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 4; % 1/3;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 8; % 1/3;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
    end
    cb = colorbar(); 
    yl = ylabel(cb,'Point Diff.','FontSize',12);
    %xlabel([titm2 ' (' let2 ') Pl. 2'],'FontSize',12,'FontName','Arial')
    %ylabel([titm1 ' (' let1 ') Pl. 1'],'FontSize',12,'FontName','Arial')
    title('Griessinger','FontSize',12,'FontName','Arial')
    
    % Match Pen : WinDiff
    subplot(3,3,4)
    imagesc(winDiffPerExpe(end:-1:1,:,1))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 6; % 0.5;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 6; % 0.5;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
    end
    cb = colorbar();
    ylabel([titm1 ' (' let1 ') Pl. 1'],'FontSize',10,'FontName','Arial')
    %yl = ylabel(cb,'Win Diff.','FontSize',12);
    %title('Win difference','FontSize',12,'FontName','Arial')
    
    % Hampton : WinDiff
    subplot(3,3,5)
    imagesc(winDiffPerExpe(end:-1:1,:,2))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 6; % 0.5;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 9; % 0.8;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
    end
    cb = colorbar();
    %yl = ylabel(cb,'Win Diff.','FontSize',12);
    %title('Win difference','FontSize',12,'FontName','Arial')
    
    % Griessinger : WinDiff
    subplot(3,3,6)
    imagesc(winDiffPerExpe(end:-1:1,:,3))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 4; % 1/3;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 8; % 1/3;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
    end
    cb = colorbar(); 
    yl = ylabel(cb,'Win Diff.','FontSize',12);
    %xlabel([titm2 ' (' let2 ') Pl. 2'],'FontSize',12,'FontName','Arial')
    
    % Match Pen : P(A or a)
    subplot(3,3,7)
    imagesc(PARL(end:-1:1,:,1))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 6; % 0.5;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 6; % 0.5;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
        hold off
    end
    %title(['P_{' titconv '}(' MSNE '|' nomParam ')'],'FontSize',12,'FontName','Arial')
    cb = colorbar(); 
    xlabel([titm2 ' (' let2 ') Pl. 2'],'FontSize',10,'FontName','Arial')
    ylabel([titm1 ' (' let1 ') Pl. 1'],'FontSize',10,'FontName','Arial')
    %yl = ylabel(cb,['P_{RL}(' MSNE '|' nomParam ')'],'FontSize',12);
    
    % Hampton : P(A or a)
    subplot(3,3,8)
    imagesc(PARL(end:-1:1,:,2))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 6; % 0.5;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 9; % 0.2;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
        hold off
    end
    %title(['P_{' titconv '}(' MSNE '|' nomParam ')'],'FontSize',12,'FontName','Arial')
    cb = colorbar(); 
    xlabel([titm2 ' (' let2 ') Pl. 2'],'FontSize',10,'FontName','Arial')
    %yl = ylabel(cb,['P_{RL}(' MSNE '|' nomParam ')'],'FontSize',12);
    
    % Griessinger : P(A or a)
    subplot(3,3,9)
    imagesc(PARL(end:-1:1,:,3))
    axis square
    xticks([1 3.5 6 8.5 11])
    yticklabels([1 0.75 0.5 0.25 0])
    yticks([1 3.5 6 8.5 11])
    xticklabels([0 0.25 0.5 0.75 1])
    if ((mod1 == 1)||(mod2 == 1))
        hold on
        if (verthoriz == 1)
            NashProb = 4; % 1/3;
            plot([NashProb NashProb],[0.5 11.5],'--','Color','k','LineWidth',1) % vertical MSNE line
        else
            NashProb = 8; % 1/3;
            plot([0.5 11.5],[NashProb NashProb],'--','Color','k','LineWidth',1) % horizontal MSNE line
        end
    end
    xlabel([titm2 ' (' let2 ') Pl. 2'],'FontSize',10,'FontName','Arial')
    cb = colorbar(); 
    yl = ylabel(cb,['P_{' joueur '}(' MSNE '|' nomParam ')'],'FontSize',12);
    set(gcf,'position',[200,200,1400,700])

    % Teobaldo's colorscale (from Turquoise to Pink)
    colorgrad1=colorGradient(TurquoiseP1,[1,1,1],10000); colorgrad2=colorGradient([1,1,1],PinkP1,10000);
    colormap([colorgrad1;colorgrad2]);
    
    %colorbar("Ticks",[0.01 0.992],"TickLabels",[0 1],"FontSize",12)
    % ax = gca(); 
    % yyaxis right
    % cb = colorbar(); 
    % yl = ylabel(cb,'Wins','FontSize',12);
    % axis([-1000 1000])

    % yl.Position(1) = min(xlim(cb));
    % yl.VerticalAlignment = 'bottom';
    % ax.PositionConstraint = 'innerposition';
    % cb.Position(1) = cb.Position(1) + 0.05;
    
    %print('-bestfit','Griessinger2024matchPenny-FictFict','-dpdf')
    %print('-bestfit','propMSNE-RandVersusRL2026','-dpdf')
end % end of if (plotMatrice)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% NEW FIGURE 2026 TO ANSWER REVIE#3
%% Evolution of proba(A or a) for RL
colorgradALL = [colorgrad1 ; colorgrad2 ; colorgrad2(end,:)];
if (mod1 == 1) % Player 1 == Rand
    if (mod2 == 1) % Player 2 : Rand, thus no RL Player
        MSNERLevo = MSNEP1evo;
        modelRL = paramVal;
        RLaction1 = 'a';
        nomParam = 'proba';
        titre = ['Evol P_{P1:Rand}(' RLaction1 ')'];
    end
end
if (mod1 == 2) % Player 1 == RL
    if (mod2 == 1) % Player 2 : Rand, thus no RL Player
        MSNERLevo = MSNEP1evo;
        modelRL = paramVal;
        RLaction1 = 'a';
        nomParam = 'alpha';
        titre = ['Evol P_{P1:RL}(' RLaction1 ')'];
    end
    if (mod2 == 2) % Player 1 : RL
        MSNERLevo = MSNEP1evo;
        modelRL = paramVal;
        RLaction1 = 'a';
        nomParam = 'alpha';
        titre = ['Evol P_{P1:RL}(' RLaction1 ')'];
    end
end
if (mod1 == 3) % Player 1 == Fictitious
    if (mod2 == 1) % Player 2 : Rand, thus no RL Player
        MSNERLevo = MSNEP1evo;
        modelRL = paramVal;
        RLaction1 = 'a';
        nomParam = 'alpha';
        titre = ['Evol P_{P1:Fict}(' RLaction1 ')'];
    end
end
if (mod1 == 4) % Player 1 == Influence
    if (mod2 == 1) % Player 2 : Rand, thus no RL Player
        MSNERLevo = MSNEP1evo;
        modelRL = paramVal;
        RLaction1 = 'a';
        nomParam = 'lambda';
        titre = ['Evol P_{P1:Infl}(' RLaction1 ')'];
    end
end
if (mod1 == 5) % Player 1 == Devaine's Infl-1
    if (mod2 == 1) % Player 2 : Rand, thus no RL Player
        MSNERLevo = MSNEP1evo;
        modelRL = paramVal;
        RLaction1 = 'a';
        nomParam = 'lambda';
        titre = ['Evol P_{P1:Infl-1}(' RLaction1 ')'];
    end
    if (mod2 == 5) % Player 2 : Devaine's Infl-1
        MSNERLevo = MSNEP1evo;
        modelRL = paramVal;
        RLaction1 = 'a';
        nomParam = 'lambda';
        titre = ['Evol P_{P1:Infl-1}(' RLaction1 ')'];
    end
end
if (mod2 == 1) % Player 2 == Rand
    if (mod1 == 1) % Player 1 : Rand, thus no RL Player
        MSNERLevo = MSNEP2evo;
        modelRL = paramVal2;
        RLaction1 = 'A';
        nomParam = 'proba';
        titre = ['Evol P_{P2:Rand}(' RLaction1 ')'];
    end
end
if (mod2 == 2) % Player 2 == RL
    MSNERLevo = MSNEP2evo;
    modelRL = paramVal2;
    RLaction1 = 'A';
    nomParam = 'alpha';
    titre = ['Evol P_{P2:RL}(' RLaction1 ')'];
end
if (mod2 == 3) % Player 1 == Fictitious
    if (mod1 == 1) % Player 1 : Rand, thus no RL Player
        MSNERLevo = MSNEP2evo;
        modelRL = paramVal2;
        RLaction1 = 'A';
        nomParam = 'alpha';
        titre = ['Evol P_{P2:Fict}(' RLaction1 ')'];
    end
end
if (mod2 == 4) % Player 1 == Influence
    if (mod1 == 1) % Player 1 : Rand, thus no RL Player
        MSNERLevo = MSNEP2evo;
        modelRL = paramVal2;
        RLaction1 = 'A';
        nomParam = 'lambda';
        titre = ['Evol P_{P2:Infl}(' RLaction1 ')'];
    end
end
if (mod2 == 5) % Player 1 == Devaine's Infl-1
    if (mod1 == 1) % Player 1 : Rand, thus no RL Player
        MSNERLevo = MSNEP2evo;
        modelRL = paramVal2;
        RLaction1 = 'A';
        nomParam = 'lambda';
        titre = ['Evol P_{P2:Infl-1}(' RLaction1 ')'];
    end
    if (mod1 == 5) % Player 1 : Devaine's Infl-1
        MSNERLevo = MSNEP2evo;
        modelRL = paramVal2;
        RLaction1 = 'A';
        nomParam = 'lambda';
        titre = ['Evol P_{P2:Infl-1}(' RLaction1 ')'];
    end
end

%% Matching Pennies
figure
for n=1:nModel
    donnees = reshape(mean(MSNERLevo(1,n,:,:)),[1 nTrial]);
    plot(donnees,'LineWidth',2,'Color',colorgradALL((n-1)*2000+1,:))
    hold on
end
NashProb = 1/2;
plot(1:nTrial,ones(1,nTrial)*NashProb,'--k')
legend([nomParam ' ' num2str(modelRL(1))],[nomParam ' ' num2str(modelRL(2))],[nomParam ' ' num2str(modelRL(3))],[nomParam ' ' num2str(modelRL(4))],[nomParam ' ' num2str(modelRL(5))],[nomParam ' ' num2str(modelRL(6))],[nomParam ' ' num2str(modelRL(7))],[nomParam ' ' num2str(modelRL(8))],[nomParam ' ' num2str(modelRL(9))],[nomParam ' ' num2str(modelRL(10))],[nomParam ' ' num2str(modelRL(11))],'Nash')
title(['Matching Pennies: ' titre])
xlabel('Trial','FontSize',12,'FontName','Arial')
ylabel(titre,'FontSize',12,'FontName','Arial')

%% Hampton
figure
for n=1:nModel
    donnees = reshape(mean(MSNERLevo(2,n,:,:)),[1 nTrial]);
    plot(donnees,'LineWidth',2,'Color',colorgradALL((n-1)*2000+1,:))
    hold on
end
if (mod1 == 2)||(mod1 == 3)||(mod1 == 4)||(mod1 == 5) % Player 1 is of interest
    NashProb = 1/5;
end
if (mod2 == 2)||(mod2 == 3)||(mod2 == 4)||(mod2 == 5) % Player 2 is of interest
    NashProb = 1/2;
end
plot(1:nTrial,ones(1,nTrial)*NashProb,'--k')
legend([nomParam ' ' num2str(modelRL(1))],[nomParam ' ' num2str(modelRL(2))],[nomParam ' ' num2str(modelRL(3))],[nomParam ' ' num2str(modelRL(4))],[nomParam ' ' num2str(modelRL(5))],[nomParam ' ' num2str(modelRL(6))],[nomParam ' ' num2str(modelRL(7))],[nomParam ' ' num2str(modelRL(8))],[nomParam ' ' num2str(modelRL(9))],[nomParam ' ' num2str(modelRL(10))],[nomParam ' ' num2str(modelRL(11))],'Nash')
title(['Hampton: ' titre])
xlabel('Trial','FontSize',12,'FontName','Arial')
ylabel(titre,'FontSize',12,'FontName','Arial')

%% Griessinger
figure
for n=1:nModel
    donnees = reshape(mean(MSNERLevo(3,n,:,:)),[1 nTrial]);
    plot(donnees,'LineWidth',2,'Color',colorgradALL((n-1)*2000+1,:))
    hold on
end
NashProb = 1/3;
plot(1:nTrial,ones(1,nTrial)*NashProb,'--k')
legend([nomParam ' ' num2str(modelRL(1))],[nomParam ' ' num2str(modelRL(2))],[nomParam ' ' num2str(modelRL(3))],[nomParam ' ' num2str(modelRL(4))],[nomParam ' ' num2str(modelRL(5))],[nomParam ' ' num2str(modelRL(6))],[nomParam ' ' num2str(modelRL(7))],[nomParam ' ' num2str(modelRL(8))],[nomParam ' ' num2str(modelRL(9))],[nomParam ' ' num2str(modelRL(10))],[nomParam ' ' num2str(modelRL(11))],'Nash')
title(['Griessinger: ' titre])
xlabel('Trial','FontSize',12,'FontName','Arial')
ylabel(titre,'FontSize',12,'FontName','Arial')
