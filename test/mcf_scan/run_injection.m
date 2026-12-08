%% Setup
verboselevel = 3;

% Load the ACHROMATs 
load('/gpfs/offline1/staff/common/alfpet/git/lattice_design/test/mcf_scan/achros.mat')

% Load the ACHROMAT 
% lattice_folder = replace(lattice_version, '-', '_');
% load([candidates_folder lattice_folder '/achro.mat'])
% ACHRO = RING';
% disp(ACHRO)
% disp(achros{1})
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

% Replace any suffixes that have been missed
cLoptions = replace_version_suffix(cLoptions, 'n1', 'v3');

%% Run cLatt options 
% Set RF voltage
V0 = 1.0E6; % Use TDR-1.1 value for easier comparison
bh = 'auto';

for i=1:length(achros)
    ACHRO = achros{i}';
    % Basic cLatt
    m4UT = m4Uc_Latt(ACHRO,['test_', int2str(i)],'Testing different mcf.',cLoptions,ACHRO_ref,...
        'corchro',true,'V0',V0,'bh',bh,'basonly','nodiag',true, ...
        'noIBS', 'verbose', verboselevel-1);

    % Add on PE
    [m4UT, exitflag] = cLatt(m4UT,'PE','verbose',verboselevel-1);

    save(['m4UT_' int2str(i) '.mat'], "m4UT")
    delete('/gpfs/offline1/staff/common/alfpet/git/lattice_design/test/mcf_scan/m4UT.mat')
end