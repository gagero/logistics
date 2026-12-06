function [G, ng, roads, V] = bootstrapGraph(doSave)
arguments(Input)
	doSave (1, 1) logical = false
end

arguments(Output)
	G digraph
	ng navGraph
	roads table
    V double
end

if ~isfile(MATFILENAME)
	gt = importMatMap; % lines, points
elseif ~exist("handle", "var")
	gt = load(MATFILENAME); % lines, points
end
%if exist("points", "var") && exist("lines", "var")
if exist("lines", "var")
	%gt.points = points;
	gt.lines = lines;
	%clear points lines;
	clear lines;
%elseif exist("point", "var") || exist("lines", "var")
	%error("Parsing failed.");
end
%% 

%gt.points.highway(gt.points.highway == "Parkoló tábla") = "";
%gt.points.highway(gt.points.highway == "via_ferrata") = "";

%tic
[G, roads, V] = buildNodes(gt, KeepLargest=true);
%toc

%ng = navGraph(states, E(keepE, :), Weight=W(keepE));
%ng = navGraph(states, G.Edges.EndNodes, Weight=G.Edges.Weight);

if doSave
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/digraph.mat", "G", "-v7.3");
	%save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/navgraph.mat", "ng", "-v7.3");
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/rawroads.mat", "roads", "-v7.3");
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/V.mat", "V", "-v7.3");
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/combined.mat", "G", "roads", "V", "-v7.3");
end
end
