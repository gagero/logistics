clear;
close all;
clc;
addpath("functions\");
%[text] Globals
loadRoads = false; %[control:checkbox:2671]{"position":[13,18]}
loadRaw = false; %[control:checkbox:6e68]{"position":[11,16]}
alwaysLoad = false; %[control:checkbox:9c5c]{"position":[14,19]}
%[text] Bootstrap logic
if exist(['binaries' filesep 'digraph.mat'], "file")
    load(['binaries' filesep 'digraph.mat']); % G
end
if exist(['binaries' filesep 'navgraph.mat'], "file")
    load(['binaries' filesep 'navgraph.mat']); % ng
end
if exist(['binaries' filesep 'rawroads.mat'], "file") && loadRoads == true
    load(['binaries' filesep 'rawroads.mat']);
end
if exist(['binaries' filesep 'hungarymap.mat'], "file") && loadRaw == true
    load(['binaries' filesep 'hungarymap.mat']);
end
if ~exist(['binaries' filesep 'digraph.mat'], "file") || ~exist(['binaries' filesep 'navgraph.mat'], "file") || ~exist(['binaries' filesep 'rawroads.mat'], "file")
    [G, ng, roads, gt] = bootstrapGraph(true);
end
if alwaysLoad
    [G, ng, roads, gt] = bootstrapGraph(false);
end
%%


%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline"}
%---
%[control:checkbox:2671]
%   data: {"defaultValue":false,"label":"loadRoads","run":"AllSections"}
%---
%[control:checkbox:6e68]
%   data: {"defaultValue":false,"label":"loadRaw","run":"AllSections"}
%---
%[control:checkbox:9c5c]
%   data: {"defaultValue":false,"label":"alwaysLoad","run":"AllSections"}
%---
