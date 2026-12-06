function gx = plotRoute(G, V, route, stopsLL, opts)
%PLOTROUTE  Draw a route on a map as one line along the real road shapes.
%
%   gx = plotRoute(G, V, route)
%   gx = plotRoute(G, V, route, stopsLL)
%   gx = plotRoute(G, V, route, stopsLL, Basemap="landcover", Color=[0 0.4 1])
%
%   G        digraph from geotable2digraph
%   V        vertex list [lat lon] (third output of geotable2digraph)
%   route    struct from planRouteDigraph or planRouteNavGraph
%   stopsLL  optional N-by-2 [lat lon] of the stops, drawn as markers
%            (first = green, last = red, others = yellow)
%
%   Name-value options: Basemap ("streets"), Color, LineWidth, Title, Axes
%   (existing geoaxes to draw into, for example to overlay two routes).
 
arguments
    G digraph
    V (:,2) double
    route struct
    stopsLL (:,2) double = zeros(0, 2)
    opts.Basemap (1,1) string = "streets"
    opts.Color (1,3) double = [0.85 0.1 0.1]
    opts.LineWidth (1,1) double = 2.5
    opts.Axes = []
    opts.Title (1,1) string = ""
end
 
e = route.Edges;
if isempty(e)
    error("plotRoute:noEdges", "The route has no edges to draw.");
end
 
% geometry of every edge, joined into one polyline
[routeLat, routeLon] = routeGeometry(G, V, e);
 
% axes
if isempty(opts.Axes)
    figure
    gx = geoaxes;
else
    gx = opts.Axes;
end
geobasemap(gx, opts.Basemap)
hold(gx, "on")
 
geoplot(gx, routeLat, routeLon, "-", Color=opts.Color, LineWidth=opts.LineWidth, ...
        DisplayName=route.Method)
 
if ~isempty(stopsLL)
    geoplot(gx, stopsLL(:,1), stopsLL(:,2), "o", MarkerFaceColor="y", MarkerEdgeColor="k", ...
            MarkerSize=9, HandleVisibility="off")
    geoplot(gx, stopsLL(1,1), stopsLL(1,2), "o", MarkerFaceColor="g", MarkerEdgeColor="k", ...
            MarkerSize=12, HandleVisibility="off")
    geoplot(gx, stopsLL(end,1), stopsLL(end,2), "o", MarkerFaceColor="r", MarkerEdgeColor="k", ...
            MarkerSize=12, HandleVisibility="off")
end
 
% zoom to the route with a margin
padLat = max(0.05 * (max(routeLat) - min(routeLat)), 0.01);
padLon = max(0.05 * (max(routeLon) - min(routeLon)), 0.01);
geolimits(gx, [min(routeLat) - padLat, max(routeLat) + padLat], ...
              [min(routeLon) - padLon, max(routeLon) + padLon])
 
if opts.Title == ""
    title(gx, sprintf("%s: %.1f km", route.Method, route.Length_m / 1000))
else
    title(gx, opts.Title)
end
hold(gx, "off")
end