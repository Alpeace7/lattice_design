%% Input argument parsing
verboselevel = 4;

%% Setup
% General environment
candidates_folder = '/gpfs/offline1/staff/common/alfpet/git/lattice_design/candidates/';

% Lattice specific data
lattice_version = 'v02-04-01-01';
date = '261116';
lattice_name = ['m4U-' date '-' lattice_version];
ver = 'v2'; % Lattice version suffix for elements

description = 'LGB lattice starting from v02_03_01_01, with larger slices, better MCF and a D1 angle of 1.3 deg.';

% Load the ACHROMAT 
lattice_folder = replace(lattice_version, '-', '_');
load([candidates_folder lattice_folder '/achro.mat'])
ACHRO = RING';
                      
% If necessary, fix missing NumIntSteps
ACHRO = mod_IntSteps(ACHRO,10,10,3,1); 

% Initialize physical apertures
% for i=2:length(ACHRO)
%     ACHRO{i}.EApertures=[11.0 11.0]*1e-3;
%     ACHRO{i}.RApertures=[-20.0 20.0 -20.0 20.0]*1e-3;
% end

% Load standard cLoptions
clear('cLoptions');
load('/gpfs/offline1/staff/common/alfpet/git/Max4U/CandidateLattices/m4U_260411_n01_43_01_01/m4U_260411_n01_43_01_01.mat')
cLoptions = m4U_260411_n01_43_01_01.cLoptions;
cLoptions.All_famsO = {'Q1_v2'; 'Q2_v2'; 'R1_v2'; 'R2_v2'; ...
                       'D1_v2'; 'D2_v2'; 'S1_v2'; 'S2_v2'; ...
                       'S3_v2'; 'S4_v2'; 'O1_v2'; 'O2_v2'; ...
                       'O3_v2'; 'D1_v2'; 'D2_v2'; 'R1_v2'; 'R2_v2'};

cLoptions.nseeds = 10;

cLoptions.ringtune_fams = {'Q1';'Q2'};   % magnet families for tune matching
cLoptions.chrom_fams    = {'S3','S4'}; % magnet families for chromaticity matching
cLoptions.sext_fams     = {'S1';'S2';'S3';'S4'}; % list of all sextupole families 
cLoptions.RBfams        = {'R1', 'R2'}; % reverse bend families

% Append lattice version suffix
for fams = {'ringtune_fams', 'chrom_fams', 'sext_fams', 'RBfams'}
    for i = 1:length(cLoptions.(fams{1}))
        cLoptions.(fams{1})(i) = {[cLoptions.(fams{1}){i} '_' ver]};
    end
end

cLoptions.DAoptions.chroms0 = [2 2]/20.0;
cLoptions.DAoptions.DAmode = 'border';
cLoptions.MAoptions.acdprange=0.01;

cLoptions.APoptions.VClim      = true;
cLoptions.APoptions.VClimfact  = 1.0;
cLoptions.APoptions.SLKlim     = false;
cLoptions.APoptions.SLKlimfact = 1.0;
cLoptions.APoptions.DKlim      = false;
cLoptions.APoptions.DKlimfact  = 1.0;
cLoptions.APoptions.VClimfile  = 'VC_R3.txt';
cLoptions.APoptions.SLKlimfile = '';
cLoptions.APoptions.DKlimfile  = '';

cLoptions.sumTabfams = {'D1_v2';'D2_v2';'';...
                        'Q1_v2';'Q2_v2';'Q3_v2';'';'';'';'';...
                        'R1_v2';'R2_v2';'';...
                        'S1_v2';'S2_v2';'S3_v2';'S4_v2';'';'';...
                        'O1_v2';'O2_v2';'O3_v2';...
                        '';'';...
                        '';'';'';'';'';''...
                         };

  cLoptions.eqsumTabfams = {'dipm';'dip';'';...
                            'Qfend';'Qdend';'Qfm_1';'';'';'';'';...
                            'Rb_U1_2';'Rb_U1_2';'';...
                            'Sdend';'Sfm';'Sd';'Sfi';'';'';...
                            'Oxx';'Oxy';'Oyy';...
                            '';''; ...
                            '';'';'';'';'';''...
                            };
 
 LatticeOptData.sumTabsca  = [2 5 0 ...
                              1 1 1 0 0 0 0 ...
                              1 1 0 ...
                              2 2 2 2 0 0 ...
                              2 2 2 ...
                              0 0 ...
                              0 0 0 0 0 0];


cLoptions.ErrorModel    = errormodel_standard_20261030('gdran',1.0,...
                            'mgalran',1.0,'mulsys',1.0,'mulran',1.0, ...
                            'strran',1.0,'bpmran',1.0, 'sagran', 1.0);
cLoptions.OCoptions.Niter = 100;

% Load reference lattice
load('/gpfs/offline1/staff/common/alfpet/git/Max4U/CandidateLattices/m4_standard/m4_standard.mat')
ACHRO_ref = m4_standard.ACHROMAT;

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

cLoptions.ERoptions.LOCOoptions.ParameterRampingCust = 'ParameterRampCust';
knobs1.Achromat={'R1_v2','R2_v2'};
knobs1.LongStraight={'Q1_v2','Q2_v2'};
knobs1.Individual={};
knobs1.Global={'D1_v2','D2_v2'};
args_def1={'NoCoupling','NoSkew'};

knobs2.Achromat={};
knobs2.LongStraight={'Q1_v2','Q2_v2'};
knobs2.Individual={'R1_v2','R2_v2'};
knobs2.Global={'D1_v2','D2_v2'};
args_def2={'NoCoupling','NoSkew'};

knobs3.Achromat={};
knobs3.LongStraight={};
knobs3.Individual={'R1_v2','R2_v2','Q1_v2','Q2_v2'};
knobs3.Global={'D1_v2','D2_v2'};
args_def3={'NoCoupling','NoSkew'};

knobs4.Achromat={};
knobs4.LongStraight={};
knobs4.Individual={'R1_v2','R2_v2','Q1_v2','Q2_v2'};
knobs4.Global={'D1_v2','D2_v2'};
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

cLoptions.ERoptions.LOCOoptions.knobs.Achromat={'R1_v2','R2_v2'};
cLoptions.ERoptions.LOCOoptions.knobs.LongStraight={'Q1_v2','Q2_v2'};
cLoptions.ERoptions.LOCOoptions.knobs.Individual={};
cLoptions.ERoptions.LOCOoptions.knobs.Global={'D1_v2','D2_v2'};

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

% Change name from n1 to v1
cLoptions = replace_n1_with_v2(cLoptions);

%% Run cLatt options 
% Set RF voltage
% V0 = 1.0E6;
V0 = 'auto';
bh = 'auto';

m4UT = m4Uc_Latt(ACHRO,lattice_name,description,cLoptions,ACHRO_ref,...
    'corchro',true,'V0',V0,'bh',bh,'basplus','nodiag',true, ...
    'noIBS', 'verbose', verboselevel-1);

function s = replace_n1_with_v2(s)
    if isstruct(s)
        for k = 1:numel(s)
            fields = fieldnames(s(k));
            for j = 1:numel(fields)
                s(k).(fields{j}) = replace_n1_with_v2(s(k).(fields{j}));
            end
        end

    elseif iscell(s)
        for k = 1:numel(s)
            s{k} = replace_n1_with_v2(s{k});
        end

    elseif ischar(s)
        s = strrep(s, '_n1', '_v2');

    elseif isstring(s)
        s = replace(s, '_n1', '_v2');
    end
end