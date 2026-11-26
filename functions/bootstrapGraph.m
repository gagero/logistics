function [G, ng, roads] = bootstrapGraph(doSave)
arguments(Input)
	doSave logical = false;
end

arguments(Output)
	G digraph
	ng navGraph
	roads table
end

if ~isfile(MATFILENAME)
	geotable = importMatMap;
elseif ~exist("handle", "var")
	geotable = load(MATFILENAME);
end
if exist("points", "var") && exist("lines", "var")
	geotable.points = points;
	geotable.lines = lines;
	clear points lines;
elseif exist("point", "var") || exist("lines", "var")
	error("Parsing failed.");
end

% keep?
geotable.points.highway(geotable.points.highway == "Parkoló tábla") = "";
geotable.points.highway(geotable.points.highway == "via_ferrata") = "";

[G, roads] = buildNodes(geotable);

% project to metres so the A* heuristic matches the edge weights
zone = floor((mean(G.Nodes.Lon) + 180) / 6) + 1;
proj = projcrs(32600 + zone); % UTM, northern hemisphere
[x, y] = projfwd(proj, G.Nodes.Lat, G.Nodes.Lon);
states = [x y];
ng = navGraph(states, G.Edges.EndNodes, Weight=G.Edges.Weight);

if doSave
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/digraph.mat", "G", "-v7.3");
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/navgraph.mat", "ng", "-v7.3"); %upload
	save("/home/gaborbg/Desktop/Logistics/Group Project/binaries/rawroads.mat", "roads", "-v7.3");
end
end
