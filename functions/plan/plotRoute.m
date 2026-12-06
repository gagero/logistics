function gx = plotRoute(G, V, route, stopsLL, opts)
%PLOTROUTE  Draw a route on a map as one line along the real road shapes.
%
%   gx = plotRoute(G, V, route)
%   gx = plotRoute(G, V, route, stopsLL)
%   gx = plotRoute(G, V, route, stopsLL, Basemap="landcover", Color=[0 0.4 1])
%
%   G        digraph from geotable2digraph
%   V        vertex list [lat lon] (third output of geotable2digraph)
%   route    struct from planBestOrder, planBestOrderNavGraph, planRouteDigraph, ...
%   stopsLL  optional N-by-2 [lat lon] of the stops in visiting order, drawn as
%            markers (first = green, last = red, others = yellow)
%
%   Name-value options: Basemap ("streets"), Color, LineWidth, Title, Name
%   (legend text, default route.Method) and Axes (existing geoaxes to draw into).
%
%   Overlaying routes: pass the returned axes to the next call. The zoom then
%   grows to cover all routes and the title is kept unless you set Title.
%
%     gx = plotRoute(G, V, r1, stopsLL1(r1.Order,:), Color=[0.85 0.1 0.1], Name="Trip A");
%          plotRoute(G, V, r2, stopsLL2(r2.Order,:), Axes=gx, Color=[0.1 0.3 0.85], Name="Trip B");
%     legend(gx, "Location", "best")
 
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
    opts.Name (1,1) string = ""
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
hadContent = ~isempty(gx.Children);          % something was drawn here before
if ~hadContent
    geobasemap(gx, opts.Basemap)
end
hold(gx, "on")
 
name = opts.Name;
if name == ""
    name = route.Method;
end
geoplot(gx, routeLat, routeLon, "-", Color=opts.Color, LineWidth=opts.LineWidth, ...
        DisplayName=name)
 
if ~isempty(stopsLL)
    geoplot(gx, stopsLL(:,1), stopsLL(:,2), "o", MarkerFaceColor="y", MarkerEdgeColor="k", ...
            MarkerSize=9, HandleVisibility="off")
    geoplot(gx, stopsLL(1,1), stopsLL(1,2), "o", MarkerFaceColor="g", MarkerEdgeColor="k", ...
            MarkerSize=12, HandleVisibility="off")
    geoplot(gx, stopsLL(end,1), stopsLL(end,2), "o", MarkerFaceColor="r", MarkerEdgeColor="k", ...
            MarkerSize=12, HandleVisibility="off")
end
 
% zoom to the route with a margin; when overlaying, grow the existing view
padLat = max(0.05 * (max(routeLat) - min(routeLat)), 0.01);
padLon = max(0.05 * (max(routeLon) - min(routeLon)), 0.01);
newLat = [min(routeLat) - padLat, max(routeLat) + padLat];
newLon = [min(routeLon) - padLon, max(routeLon) + padLon];
if hadContent
    [oldLat, oldLon] = geolimits(gx);
    newLat = [min(oldLat(1), newLat(1)), max(oldLat(2), newLat(2))];
    newLon = [min(oldLon(1), newLon(1)), max(oldLon(2), newLon(2))];
end
geolimits(gx, newLat, newLon)
 
if opts.Title ~= ""
    title(gx, opts.Title)
elseif ~hadContent
    title(gx, sprintf("%s: %.1f km", route.Method, route.Length_m / 1000))
end
hold(gx, "off")
end