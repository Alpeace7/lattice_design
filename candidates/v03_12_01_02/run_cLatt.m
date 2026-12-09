%% Setup
verboselevel = 4;
% General environment
candidates_folder = '/gpfs/offline1/staff/common/alfpet/git/lattice_design/candidates/';

% Lattice specific data
lattice_version = 'v03-12-01-02';
date = '261209';
lattice_name = ['m4U-' date '-' lattice_version];
ver = 'v3'; % Lattice version suffix for elements

description = 'Realistic LGB lattice with 1.4 deg D1 angle,  TDR-1.1 nonlinear settings and a mcf of 5.6e-5.';

% Load the ACHROMAT 
lattice_folder = replace(lattice_version, '-', '_');
load([candidates_folder lattice_folder '/achro.mat'])
ACHRO = RING';
%% General options taken from m4Uc_261028_n02_02_02_01_EM_standard_20261030
cLoptions.APoptions.VClim      = true;
cLoptions.APoptions.VClimfact  = 1.0;
cLoptions.APoptions.SLKlim     = false;
cLoptions.APoptions.SLKlimfact = 1.0;
cLoptions.APoptions.DKlim      = false;
cLoptions.APoptions.DKlimfact  = 1.0;
cLoptions.APoptions.VClimfile  = 'VC_M4U.txt';
cLoptions.APoptions.SLKlimfile = '';
cLoptions.APoptions.DKlimfile  = '';


% cLoptions.All_famsO     = LatticeOptData.All_famsO; 
cLoptions.ringtune_fams = {'Q1_v3';'Q2_v3'};% LatticeOptData.ringtune_fams;  
cLoptions.chrom_fams = {'S[346]_v3';...   % defocusing, beside the D2 dipoles
                        'S[57]_v3'};   % focusing, between the R2 pairs;     
cLoptions.sext_fams     = {'S1_v3';'S2_v3';'S3_v3';'S4_v3';'S5_v3';'S6_v3';'S7_v3'};
cLoptions.RBfams        = {'R1_v3';'R2_v3'};
cLoptions.DAoptions.chroms0 = [2 2]/20.0;
cLoptions.DAoptions.DAmode = 'border';
cLoptions.DAoptions.flatseeds = true;
cLoptions.MAoptions.acdprange=0.02;
cLoptions.sumTabfams = {'D1_v3';'D2_v3';'';...
                        'Q1_v3';'Q2_v3';'Q3_v3';'';'';'';'';...
                        'R1_v3';'R2_v3';'';...
                        'S1_v3';'S2_v3';'S3_v3';'S4_v3';'S5_v3';'S6_v3';'S7_v3';...
                        'O1_v3';'O2_v3';'O3_v3';...
                        '';'';...
                        '';'';'';'';'';''...
                        };
cLoptions.sumTabsca  = [2 5 0 ...
                        1 1 1 0 0 0 0 ...
                        1 1 0 ...
                        2 2 2 2 2 2 2 ...
                        2 2 2 ...
                        0 0 ...
                        0 0 0 0 0 0];
cLoptions.eqsumTabfams = {'dipm';'dip';'';...
                           'Qfend';'Qdend';'Rb_U1_1';'';'';'';'';...
                           'Rb_U1_2';'Rb_U1_2';'';...
                           'Sdend';'Sfm';'Sd';'Sd';'Sfi';'Sd';'Sfi';...
                           'Oxx';'Oxy';'Oyy';...
                           '';''; ...
                           '';'';'';'';'';''...
                           };
cLoptions.nseeds        = 10;

cLoptions.ErrorModel    = errormodel_standard_20261030('gdran',1.0,...
                            'mgalran',1.0,'mulsys',1.0,'mulran',1.0, ...
                            'strran',1.0,'bpmran',1.0);

cLoptions.OCoptions.Niter = 100;
% cLoptions.TMoptions=LatticeOptData.TMoptions;

load('/gpfs/offline1/staff/common/alfpet/git/Max4U/CandidateLattices/m4_standard/m4_standard.mat');
ACHRO_ref = m4_standard.ACHROMAT;

%% LOCO options taken from m4Uc_261028_n02_02_02_01_EM_20250309_LO_PR_str6(
cLoptions.ERoptions.corrLOCOf                    = true;
cLoptions.ERoptions.runParallelf                 = true;
cLoptions.ERoptions.LOCOoptions.nit              = 5; 
cLoptions.ERoptions.LOCOoptions.maxIter          = 10; 
cLoptions.ERoptions.LOCOoptions.minChi2          = 3.0; 
cLoptions.ERoptions.LOCOoptions.minChi2dev       = 0.05; 
cLoptions.ERoptions.LOCOoptions.seedtosave       = 1;

cLoptions.ERoptions.LOCOoptions.coupling         = 'NoCoupling_no'; 
cLoptions.ERoptions.LOCOoptions.ParameterRamping = 'ParameterRamp_no'; 
cLoptions.ERoptions.LOCOoptions.ParRampStep      = 4; 

% General principle to update strategy 6:
% Q3_v3: where R1_n1 was in strategy 6
% R1_v3: where R2_n1 was in strategy 6
cLoptions.ERoptions.LOCOoptions.ParameterRampingCust = 'ParameterRampCust';
knobs1.Achromat={'Q3_v3', 'R1_v3','R2_v3'};
knobs1.LongStraight={'Q1_v3','Q2_v3'};
knobs1.Individual={};
knobs1.Global={'D1_v3','D2_v3'};
args_def1={'NoCoupling','NoSkew'};

knobs2.Achromat={};
knobs2.LongStraight={'Q1_v3','Q2_v3'};
knobs2.Individual={'Q3_v3','R1_v3','R2_v3'};
knobs2.Global={'D1_v3','D2_v3'};
args_def2={'NoCoupling','NoSkew'};

knobs3.Achromat={};
knobs3.LongStraight={};
knobs3.Individual={'Q1_v3','Q2_v3','Q3_v3','R1_v3','R2_v3'};
knobs3.Global={'D1_v3','D2_v3'};
args_def3={'NoCoupling','NoSkew'};

knobs4.Achromat={};
knobs4.LongStraight={};
knobs4.Individual={'Q1_v3','Q2_v3','Q3_v3','R1_v3','R2_v3'};
knobs4.Global={'D1_v3','D2_v3'};
args_def4={'NoCoupling_no','NoSkew_no'};


cLoptions.ERoptions.LOCOoptions.ParRampstrat = ...
    {{knobs1,args_def1};{knobs2,args_def2};...
     {knobs3,args_def3};{knobs4,args_def4}};
   
cLoptions.ERoptions.LOCOoptions.knobs.NoSkew = 'NoSkew_no'; 
cLoptions.ERoptions.LOCOoptions.knobs.asymmetricSplit = 'asymmetricSplit_no';
cLoptions.ERoptions.LOCOoptions.knobs.splitKnobsAchromat='splitKnobsAchromat_no';
cLoptions.ERoptions.LOCOoptions.knobs.splitKnobsLongStraight='splitKnobsLongStraight_no';
cLoptions.ERoptions.LOCOoptions.knobs.individualDipoleGradients='individualDipoleGradients_no';
cLoptions.ERoptions.LOCOoptions.knobs.individualGradients='individualGradients_no';
cLoptions.ERoptions.LOCOoptions.knobs.allIndividual='allIndividual_no';

cLoptions.ERoptions.LOCOoptions.knobs.Achromat={'Q3_v3','R1_v3','R2_v3'};
cLoptions.ERoptions.LOCOoptions.knobs.LongStraight={'Q1_v3','Q2_v3'};
cLoptions.ERoptions.LOCOoptions.knobs.Individual={};
cLoptions.ERoptions.LOCOoptions.knobs.Global={'D1_v3','D2_v3'};

cLoptions.ERoptions.LOCOoptions.LocoFlags.Normalization.ByRMSFlag = 0;
cLoptions.ERoptions.LOCOoptions.LocoFlags.HorizontalDispersionWeight = 30;
cLoptions.ERoptions.LOCOoptions.LocoFlags.VerticalDispersionWeight = 1; 
cLoptions.ERoptions.LOCOoptions.LocoFlags.CMFitKicks  = 'Yes';
cLoptions.ERoptions.LOCOoptions.LocoFlags.BPMFitGains = 'Yes';
cLoptions.ERoptions.LOCOoptions.LocoFlags.Coupling          = 'No';  
cLoptions.ERoptions.LOCOoptions.LocoFlags.CMFitCoupling     = 'No';
cLoptions.ERoptions.LOCOoptions.LocoFlags.BPMFitCoupling    = 'No';
cLoptions.ERoptions.LOCOoptions.LocoFlags.Method.Name = 'Levenberg-Marquardt';  
cLoptions.ERoptions.LOCOoptions.LocoFlags.Method.Lambda = 0.001;
cLoptions.ERoptions.LOCOoptions.LocoFlags.Method.maxIter = 15;
cLoptions.ERoptions.LOCOoptions.LocoFlags.SVmethod = 1e-8;
cLoptions.ERoptions.LOCOoptions.LocoFlags.Method.TikhonovParameter = 1e-5;

% Replace any suffixes that have been missed
cLoptions = replace_version_suffix(cLoptions, 'n1', 'v3');

%% Run cLatt options 
% Set RF voltage
V0 = 1.0E6; % Use TDR-1.1 value for easier comparison
bh = 'auto';

% Loco flag works in feature/cLoptions-defaults branch
m4UT = m4Uc_Latt(ACHRO,lattice_name,description,cLoptions,ACHRO_ref,...
    'corchro',true,'V0',V0,'bh',bh,'basplus','nodiag',true, ...
    'noIBS', 'loco', 'verbose', verboselevel-1);