%% Setup
verboselevel = 4;
% General environment
candidates_folder = '/gpfs/offline1/staff/common/alfpet/git/lattice_design/candidates/';

% Lattice specific data
lattice_version = 'v03-12-01-02';
date = '261209';
lattice_name = ['m4U-' date '-' lattice_version];
ver = 'v3'; % Lattice version suffix for elements

description = 'Realistic LGB lattice with 1.4 deg D1 angle, TDR-1.1 nonlinear settings and a mcf of 5.6e-5.';

% Load the ACHROMAT 
lattice_folder = replace(lattice_version, '-', '_');
load([candidates_folder lattice_folder '/achro.mat'])
ACHRO = RING';

% Load reference
load('/gpfs/offline1/staff/common/alfpet/git/Max4U/CandidateLattices/m4_standard/m4_standard.mat');
ACHRO_ref = m4_standard.ACHROMAT;

% Load standard cLoptions
cLoptions = cLoptions_261209(ACHRO, ver);

%% Update ring families
cLoptions.All_famsO = {...
    'D1_v3';'D2_v3';...
    'R1_v3';'R2_v3';...
    'Q1_v3';'Q2_v3';'Q3_v3';...
    'S1_v3';'S2_v3';'S3_v3';'S4_v3';'S5_v3';'S6_v3';'S7_v3';...
    'O1_v3';'O2_v3';'O3_v3';}
cLoptions.ringtune_fams = {'Q1_v3';'Q2_v3'};% LatticeOptData.ringtune_fams;  
cLoptions.chrom_fams = {'S[346]_v3';...   % defocusing, beside the D2 dipoles
                        'S[57]_v3'};   % focusing, between the R2 pairs;     
cLoptions.sext_fams     = {'S1_v3';'S2_v3';'S3_v3';'S4_v3';'S5_v3';'S6_v3';'S7_v3'};
cLoptions.RBfams        = {'R1_v3';'R2_v3'};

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

%% Update LOCO options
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

cLoptions.ERoptions.LOCOoptions.knobs.Achromat={'Q3_v3','R1_v3','R2_v3'};
cLoptions.ERoptions.LOCOoptions.knobs.LongStraight={'Q1_v3','Q2_v3'};
cLoptions.ERoptions.LOCOoptions.knobs.Individual={};
cLoptions.ERoptions.LOCOoptions.knobs.Global={'D1_v3','D2_v3'};
% cLoptions.nseeds = 1;

%% Run cLatt options 
% Set RF voltage
V0 = 1.0E6; % Use TDR-1.1 value for easier comparison
bh = 'auto';

% Loco flag works in feature/cLoptions-defaults branch
m4UT = m4Uc_Latt(ACHRO,lattice_name,description,cLoptions,ACHRO_ref,...
    'corchro',true,'V0',V0,'bh',bh,'bascor','nodiag',true, ...
    'noIBS', 'verbose', verboselevel-1);

%%
% cLatt(m4UT,'loco','verbose',verboselevel-1); 