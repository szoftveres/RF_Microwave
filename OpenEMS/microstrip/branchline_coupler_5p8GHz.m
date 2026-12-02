% script

addpath('/home/mk/tmp/RF_Microwave/OpenEMS/openems/share/openEMS/matlab')
addpath('/home/mk/tmp/RF_Microwave/OpenEMS/openems/share/CSXCAD/matlab')

addpath("../../RFlib");

close all
clear
clc

% setup the simulation
physical_constants;
unit = 1e-3; % all length in mm


% setup FDTD parameter & excitation function
f0 = 5.8e9; % center frequency
max_recursion_depth(2048)
fc = 1.5e9;

%setup feeding
feed.R = 50;     %feed resistance

%open AppCSXCAD and show

disp( '1) Show model' );
disp( '2) Run simulation' );
disp( '3) Show model & Run simulation' );

show = 0;
runsim = 0;

EXP = input("Enter a choice:");
if (EXP == 1)
  show = 1;
  runsim = 0;
elseif (EXP == 2)
  show = 0;
  runsim = 1;
elseif (EXP == 3)
  show = 1;
  runsim = 1;
else
  disp( 'Script terminated' );
  return;
end


% OSHPark 4-layer 
%  * h = 0.2 mm
%  * Dk = 3.61
%  * W @ 50 ohm = 0.382 mm
%  * min. width = 0.127 mm (5 mil)

%  _______________________________________________         +
% |                                               |\      /|\
% |                      | |                      | |      |
% |                      | |                      | |      |
% |                      | |                      | |      |
% |                      | |                      | |      |
% |                      | |                      | |      |
% |                      | |                      | |       
% |                      | |                      | |      Y
% |                      | |                      | |       
% |                      | |                      | |      |
% |                      | |                      | |      |
% |                      | |                      | |      |
% |                      | |                      | |      |
% |                      | |                      | |      |
% |                      | |                      | |      |
% |_______________________________________________| |     \|/
%  \_______________________________________________\|      -
%
%              - <------- X --------> +



% setup CSXCAD geometry & mesh
CSX = InitCSX();



% ============== Materials ======================

CSX = AddMetal( CSX, 'copper' ); % create a perfect electric conductor (PEC)
% Isola FR408HR @ 5GHz
losstangent = 0.0098; 
substrate.epsR   = 3.61;
substrate.kappa  = losstangent * 2*pi*f0 * EPS0*substrate.epsR;

CSX = AddMaterial(CSX, 'substrate');
CSX = SetMaterialProperty(CSX, 'substrate', 'Epsilon', substrate.epsR, 'Kappa', substrate.kappa);

% ============== Substrate ======================

substrate.x = 12;             % X of substrate
substrate.y = 12;           % Y of substrate
substrate.cells = 8;               % use 4 cells for meshing substrate
substrate.thickness = 0.2;         % thickness of substrate

% Substrate 
start = [-substrate.x/2 -substrate.y/2 0];
stop = start + [substrate.x substrate.y -substrate.thickness];
CSX = AddBox( CSX, 'substrate', 10,  start, stop);


copper_thickness = 0.035;
line50_width = 0.381;         % X
line35_width = 0.64;         % X
line50_length = 7.25;     % 7
feedline_end = 0;

lower35_len = 1.2;
vert35_len = 1.85;
upper35_len = 1.2;


% ============== Upper Line 35 ======================

start = [-(line50_length/2) -(lower35_len/2 + line35_width) (0)];
stop = start + [-(line35_width) -(upper35_len) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [-(line50_length/2) (lower35_len/2 + line35_width) (0)];
stop = start + [-(line35_width) (upper35_len) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [(line50_length/2) -(lower35_len/2 + line35_width) (0)];
stop = start + [(line35_width) -(upper35_len) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [(line50_length/2) (lower35_len/2 + line35_width) (0)];
stop = start + [(line35_width) (upper35_len) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

% ============== Miter upper ======================

x1 = (line50_length/2);
x2 = (line50_length/2 + line35_width);
y1 = (lower35_len/2);
y2 = (lower35_len/2 + line35_width);

vertex1 = [x1 y2]; vertex2 = [x1 y1]; vertex3 = [x2 y2]; p = rot90(rot90(rot90([vertex1; vertex2; vertex3])));
CSX = AddLinPoly( CSX, 'copper', 20, 2, 0, p, copper_thickness, 'CoordSystem',0);

vertex1 = [x1 -y2]; vertex2 = [x1 -y1]; vertex3 = [x2 -y2]; p = rot90(rot90(rot90([vertex1; vertex2; vertex3])));
CSX = AddLinPoly( CSX, 'copper', 20, 2, 0, p, copper_thickness, 'CoordSystem',0);

vertex1 = [-x1 y2]; vertex2 = [-x1 y1]; vertex3 = [-x2 y2]; p = rot90(rot90(rot90([vertex1; vertex2; vertex3])));
CSX = AddLinPoly( CSX, 'copper', 20, 2, 0, p, copper_thickness, 'CoordSystem',0);

vertex1 = [-x1 -y2]; vertex2 = [-x1 -y1]; vertex3 = [-x2 -y2]; p = rot90(rot90(rot90([vertex1; vertex2; vertex3])));
CSX = AddLinPoly( CSX, 'copper', 20, 2, 0, p, copper_thickness, 'CoordSystem',0);

% ============== Vert Line 35 ======================

start = [(line50_length/2) (lower35_len/2) (0)];
stop = start + [-(vert35_len) (line35_width) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [-(line50_length/2) (lower35_len/2) (0)];
stop = start + [(vert35_len) (line35_width) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [(line50_length/2) -(lower35_len/2) (0)];
stop = start + [-(vert35_len) -(line35_width) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [-(line50_length/2) -(lower35_len/2) (0)];
stop = start + [(vert35_len) -(line35_width) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

% ============== Lower Line 35 ======================

start = [-(line50_length/2 - vert35_len) -(lower35_len/2) (0)];
stop = start + [(line35_width) (lower35_len) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [(line50_length/2 - vert35_len) -(lower35_len/2) (0)];
stop = start + [-(line35_width) (lower35_len) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

% ============== Miter lower ======================

x1 = (line50_length/2 - vert35_len - line35_width);
x2 = (line50_length/2 - vert35_len);
y1 = (lower35_len/2);
y2 = (lower35_len/2 + line35_width);

vertex1 = [x1 y1]; vertex2 = [x2 y1]; vertex3 = [x2 y2]; p = rot90(rot90(rot90([vertex1; vertex2; vertex3])));
CSX = AddLinPoly( CSX, 'copper', 20, 2, 0, p, copper_thickness, 'CoordSystem',0);

vertex1 = [x1 -y1]; vertex2 = [x2 -y1]; vertex3 = [x2 -y2]; p = rot90(rot90(rot90([vertex1; vertex2; vertex3])));
CSX = AddLinPoly( CSX, 'copper', 20, 2, 0, p, copper_thickness, 'CoordSystem',0);

vertex1 = [-x1 y1]; vertex2 = [-x2 y1]; vertex3 = [-x2 y2]; p = rot90(rot90(rot90([vertex1; vertex2; vertex3])));
CSX = AddLinPoly( CSX, 'copper', 20, 2, 0, p, copper_thickness, 'CoordSystem',0);

vertex1 = [-x1 -y1]; vertex2 = [-x2 -y1]; vertex3 = [-x2 -y2]; p = rot90(rot90(rot90([vertex1; vertex2; vertex3])));
CSX = AddLinPoly( CSX, 'copper', 20, 2, 0, p, copper_thickness, 'CoordSystem',0);

% ============== Line 50 ======================

start = [-(line50_length/2) (lower35_len/2 + line35_width + upper35_len) (0)];
stop = start + [(line50_length) -(line50_width) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [-(line50_length/2) -(lower35_len/2 + line35_width + upper35_len) (0)];
stop = start + [(line50_length) (line50_width) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

% ============== Feedline 1 ======================

start = [-(line50_length/2) (lower35_len/2 + line35_width + upper35_len) (0)];
stop = start + [-(line50_width) (substrate.y/2 - start(2)) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [-(line50_length/2) (-substrate.y/2) (0)];
stop = start + [-(line50_width) (0) (-substrate.thickness)];
[CSX port{1}] = AddLumpedPort(CSX, 50, 1, feed.R, start, stop, [0 0 1], true);  % port field: Z direction

% ============== Feedline 2 ======================

start = [-(line50_length/2) -(lower35_len/2 + line35_width + upper35_len) (0)];
stop = start + [-(line50_width) -(substrate.y/2 + start(2)) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [-(line50_length/2) (substrate.y/2) (0)];
stop = start + [-(line50_width) (0) (-substrate.thickness)];
[CSX port{2}] = AddLumpedPort(CSX, 50, 2, feed.R + 25, start, stop, [0 0 1], false);  % port field: Z direction

% ============== Feedline 3 ======================

start = [(line50_length/2) -(lower35_len/2 + line35_width + upper35_len) (0)];
stop = start + [(line50_width) -(substrate.y/2 + start(2)) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [(line50_length/2) (-substrate.y/2) (0)];
stop = start + [(line50_width) (0) (-substrate.thickness)];
[CSX port{3}] = AddLumpedPort(CSX, 50, 3, feed.R, start, stop, [0 0 1], false);  % port field: Z direction

% ============== Feedline 4 ======================

start = [(line50_length/2) (lower35_len/2 + line35_width + upper35_len) (0)];
stop = start + [(line50_width) (substrate.y/2 - start(2)) (copper_thickness)];
CSX = AddBox( CSX, 'copper', 20,  start, stop);

start = [(line50_length/2) (substrate.y/2) (0)];
stop = start + [(line50_width) (0) (-substrate.thickness)];
[CSX port{4}] = AddLumpedPort(CSX, 50, 4, feed.R + 25, start, stop, [0 0 1], false);  % port field: Z direction

% =============================================================================
% size of the simulation box
SimBox = [substrate.x  substrate.y*1.1];


FDTD = InitFDTD('NrTS',  160000, 'EndCriteria', 1e-4 ); % -30 dB
FDTD = SetGaussExcite( FDTD, f0, fc );
BC = {'MUR' 'MUR' 'MUR' 'MUR' 'PEC' 'MUR'}; % boundary conditions
FDTD = SetBoundaryCond( FDTD, BC );


%initialize the mesh with the "air-box" dimensions
mesh.x = [-SimBox(1)/2 SimBox(1)/2];
mesh.y = [-SimBox(2)/2 SimBox(2)/2];
mesh.z = [-substrate.thickness substrate.thickness*20];


% add extra cells to discretize the substrate1 thickness
mesh.z = [linspace(0 ,-substrate.thickness, substrate.cells+1) mesh.z];



%  This makes things very slow
more_mesh = DetectEdges(CSX, [], 'SetProperty','copper');  % copper previously
  mesh.x = [mesh.x SmoothMeshLines(more_mesh.x, 1.5)];
  mesh.y = [mesh.y SmoothMeshLines(more_mesh.y, 1.5)];


%% finalize the mesh
% generate a smooth mesh with max. cell size: lambda_min / 40
mesh = DetectEdges(CSX, mesh);
mesh = SmoothMesh(mesh, c0 / (f0+fc) / unit / 400);
CSX = DefineRectGrid(CSX, unit, mesh);

%% E-field dump

efield_x_dump_start = [-(SimBox(1)/2) 0 -substrate.thickness];
efield_x_dump_stop = efield_x_dump_start + [SimBox(1) 0 substrate.thickness*20];

%CSX = AddDump(CSX,'Ef','DumpType', 10, 'Frequency', f0);   %% Frequency domain efield
CSX = AddDump(CSX,'Efield_x','DumpType', 0, 'DumpMode', 2);     %% Time domain efield
CSX = AddBox(CSX, 'Efield_x', 1, efield_x_dump_start, efield_x_dump_stop);

efield_y_dump_start = [0 -(SimBox(2)/2) -substrate.thickness];
efield_y_dump_stop = efield_y_dump_start + [0 SimBox(2) substrate.thickness*20];

%CSX = AddDump(CSX,'Ef','DumpType', 10, 'Frequency', f0);   %% Frequency domain efield
CSX = AddDump(CSX,'Efield_y','DumpType', 0, 'DumpMode', 2);     %% Time domain efield
CSX = AddBox(CSX, 'Efield_y', 1, efield_y_dump_start, efield_y_dump_stop);


% prepare simulation folder
Sim_Path = 'tmp_MICROSTRIP_STRAIGHT';
Sim_CSX = 'MICROSTRIP_STRAIGHT.xml';

try confirm_recursive_rmdir(false,'local'); end

[status, message, messageid] = rmdir( Sim_Path, 's' ); % clear previous directory
[status, message, messageid] = mkdir( Sim_Path ); % create empty simulation folder

% write openEMS compatible xml-file
WriteOpenEMS( [Sim_Path '/' Sim_CSX], FDTD, CSX );

% show the structure
if (show == 1)
  CSXGeomPlot( [Sim_Path '/' Sim_CSX] );
end

if (runsim != 1)
  disp( 'Script terminated' );
  return;
end

% run openEMS
RunOpenEMS( Sim_Path, Sim_CSX);  %RunOpenEMS( Sim_Path, Sim_CSX, '--debug-PEC -v');

% postprocessing & do the plots
freq = linspace( f0-fc, f0+fc, 201 );
markeridx = 101;
port = calcPort(port, Sim_Path, freq);

ts = sweep2ts(freq);

s11 = port{1}.uf.ref ./ port{1}.uf.inc;
s21 = port{2}.uf.ref ./ port{1}.uf.inc; % 90 deg port
s41 = port{4}.uf.ref ./ port{1}.uf.inc; % 180 deg port
s31 = port{3}.uf.ref ./ port{1}.uf.inc; % iso deg port

f_res_idx = find(s11==min(s11));

fres = freq(f_res_idx)
freq(markeridx)

((angle(s41)(markeridx) / pi * 180) + 360) - ((angle(s21)(markeridx) / pi * 180) + 360)
((angle(s21)(markeridx) / pi * 180) + 360) - ((angle(s41)(markeridx) / pi * 180) + 360)

((angle(s31)(markeridx) / pi * 180) + 360) - ((angle(s21)(markeridx) / pi * 180) + 360)
((angle(s21)(markeridx) / pi * 180) + 360) - ((angle(s31)(markeridx) / pi * 180) + 360)

figure;

uicontrol ("style", "text", "units", "normalized", "string", "90deg port",
           "horizontalalignment", "left", "position", [0.7 0.1 0.18 0.04]);

for fp = 1:length(freq)
    ts.points(fp).f = freq(fp);
    ts.points(fp).S(1,1) = s11(fp);
    ts.points(fp).S(2,1) = s21(fp);
end

plot2ports_fwd(ts, markeridx);

figure;

uicontrol ("style", "text", "units", "normalized", "string", "180deg port",
           "horizontalalignment", "left", "position", [0.7 0.1 0.18 0.04]);

for fp = 1:length(freq)
    ts.points(fp).f = freq(fp);
    ts.points(fp).S(1,1) = s11(fp);
    ts.points(fp).S(2,1) = s41(fp);
end

plot2ports_fwd(ts, markeridx);

figure;

uicontrol ("style", "text", "units", "normalized", "string", "iso port",
           "horizontalalignment", "left", "position", [0.7 0.1 0.18 0.04]);

for fp = 1:length(freq)
    ts.points(fp).f = freq(fp);
    ts.points(fp).S(1,1) = s11(fp);
    ts.points(fp).S(2,1) = s31(fp);
end

plot2ports_fwd(ts, markeridx);


pause();

