%% Setup
verboselevel = 4;
% General environment
candidates_folder = '/gpfs/offline1/staff/common/alfpet/git/lattice_design/candidates/';

% Lattice specific data
lattice_version = 'n02-02-02-01';
lattice_name    = 'm4U-261028-n02-02-02-01';
description     = 'Gustavos optimization of TDR-1, tune nudge + sextupole family break-up';

% Load the ACHROMAT 
% Taken from Max4U/CandidateLattices/m4U_261028_n02_02_02_01/m4U_261028_n02_02_02_01_achro.matm
lattice_folder = replace(lattice_version, '-', '_');
load([candidates_folder lattice_folder '/achro.mat'])
ACHRO = ACHROMAT;

% Load reference lattice
load('/gpfs/offline1/staff/common/alfpet/git/Max4U/CandidateLattices/m4_standard/m4_standard.mat');
ACHRO_ref = m4_standard.ACHROMAT;

% Load standard cLoptions
cLoptions = cLoptions_261209(ACHRO);

% Set RF voltage
V0 = 'auto'; 
bh = 'auto';

%% Run m4Uc_Latt
m4UT = m4Uc_Latt(ACHRO,lattice_name,description,cLoptions,ACHRO_ref,...
    'corchro',true,'V0',V0,'bh',bh,'bascor','nodiag',true, ...
    'noIBS', 'verbose', verboselevel-1);