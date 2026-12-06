function exportRouteHTML(G, V, routes, stopsLL, filename, opts)
%EXPORTROUTEHTML  Write one or several planned routes to an interactive HTML map.
%
%   exportRouteHTML(G, V, route, stopsLL)
%   exportRouteHTML(G, V, {r1, r2}, {stopsLL1, stopsLL2}, "routes.html", Names=["Trip A" "Trip B"])
%
%   G, V      from geotable2digraph
%   routes    a route struct, or a cell array {r1, r2, ...} of route structs
%             (a struct array works too if all routes have the same fields)
%   stopsLL   N-by-2 [lat lon] used for every route, or a cell array with one
%             N-by-2 matrix per route, always in the order the stops were given
%             to the planner (route.Order puts them in visiting order; a route
%             without an Order field is taken as already in order)
%   filename  output file, default "route.html"
%
%   Name-value options
%     Title   heading of the info box (default "Routes")
%     Names   one name per route (default "Route 1", "Route 2", ...); must be unique
%
%   Every route gets its own colour and can be switched on and off in the layer
%   box on the page. The coordinates are written into the file, but the page loads
%   the Leaflet library and the map tiles from the internet, so it needs a
%   connection. The map shows OpenStreetMap data, so keep the credit it displays.
 
arguments
    G digraph
    V (:,2) double
    routes
    stopsLL
    filename (1,1) string = "route.html"
    opts.Title (1,1) string = "Routes"
    opts.Names (1,:) string = string.empty
end
 
%% Normalise the inputs to cell arrays with one entry per route
if isstruct(routes)
    routes = num2cell(routes);
end
k = numel(routes);
if ~iscell(stopsLL)
    stopsLL = repmat({stopsLL}, 1, k);
end
if numel(stopsLL) ~= k
    error("exportRouteHTML:stopsCount", "Give one stops matrix per route (%d routes, %d matrices).", k, numel(stopsLL));
end
names = opts.Names;
if isempty(names)
    names = "Route " + string(1:k);
end
if numel(names) ~= k || numel(unique(names)) ~= k
    error("exportRouteHTML:names", "Names must contain one unique name per route.");
end
 
esc = @(s) replace(replace(replace(replace(s, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"), "'", "&#39;");
palette = ["#d91a1a" "#1f77b4" "#ff7f0e" "#9467bd" "#8c564b" "#e377c2" "#17becf" "#555555"];
 
%% Data for the page
data = cell(1, k);
for i = 1:k
    r = routes{i};
    if isempty(r.Edges)
        error("exportRouteHTML:noEdges", "Route %d has no edges to export.", i);
    end
    [lat, lon] = routeGeometry(G, V, r.Edges);
 
    S = stopsLL{i};
    if isfield(r, "Order")
        order = r.Order;
    else
        order = 1:size(S, 1);
    end
 
    data{i} = struct( ...
        "name",   esc(names(i)), ...
        "color",  palette(mod(i - 1, numel(palette)) + 1), ...
        "km",     round(r.Length_m / 1000, 1), ...
        "path",   round([lat lon], 6), ...
        "stops",  round(S(order, :), 6), ...
        "labels", string(order));
end
dataJson = jsonencode(data);                              % a cell array always becomes a JSON array
 
%% Page
html = strjoin([
    "<!doctype html>"
    "<html lang='en'><head><meta charset='utf-8'>"
    "<meta name='viewport' content='width=device-width, initial-scale=1'>"
    "<title>@@TITLE@@</title>"
    "<link rel='stylesheet' href='https://unpkg.com/leaflet@1.9.4/dist/leaflet.css'>"
    "<style>"
    "html,body,#map{height:100%;margin:0}"
    ".info{background:#fff;padding:6px 10px;border-radius:4px;box-shadow:0 0 6px rgba(0,0,0,.3);font:14px/1.4 sans-serif}"
    ".sw{display:inline-block;width:12px;height:12px;margin-right:6px}"
    "</style></head><body><div id='map'></div>"
    "<script src='https://unpkg.com/leaflet@1.9.4/dist/leaflet.js'></script>"
    "<script>"
    "var data = @@DATA@@;"
    "var map = L.map('map');"
    "L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {maxZoom: 19, attribution: '&copy; OpenStreetMap contributors'}).addTo(map);"
    "var overlays = {};"
    "data.forEach(function (r) {"
    "  var g = L.featureGroup();"
    "  L.polyline(r.path, {color: r.color, weight: 5, opacity: 0.85}).addTo(g);"
    "  r.stops.forEach(function (s, i) {"
    "    var last = (i === r.stops.length - 1);"
    "    var fill = (i === 0) ? '#2ca02c' : (last ? '#d62728' : '#ffd700');"
    "    var role = (i === 0) ? 'start' : (last ? 'destination' : 'waypoint');"
    "    L.circleMarker([s[0], s[1]], {radius: 8, color: r.color, weight: 3, fillColor: fill, fillOpacity: 1})"
    "     .bindTooltip(r.name + ': stop ' + r.labels[i] + ' (' + role + ')').addTo(g);"
    "  });"
    "  g.addTo(map);"
    "  overlays[r.name] = g;"
    "});"
    "map.fitBounds(L.featureGroup(Object.values(overlays)).getBounds(), {padding: [30, 30]});"
    "if (data.length > 1) { L.control.layers(null, overlays, {collapsed: false, position: 'topright'}).addTo(map); }"
    "var box = L.control({position: 'bottomleft'});"
    "box.onAdd = function () {"
    "  var d = L.DomUtil.create('div', 'info');"
    "  var h = '<b>@@TITLE@@</b>';"
    "  data.forEach(function (r) {"
    "    h += '<br><span class=\'sw\' style=\'background:' + r.color + '\'></span>' + r.name + ': ' + r.km.toFixed(1) + ' km';"
    "  });"
    "  d.innerHTML = h;"
    "  return d;"
    "};"
    "box.addTo(map);"
    "</script></body></html>"
    ], newline);
 
html = replace(html, "@@TITLE@@", esc(opts.Title));
html = replace(html, "@@DATA@@",  dataJson);
 
%% Write
fid = fopen(filename, "w", "n", "UTF-8");
if fid < 0
    error("exportRouteHTML:cannotOpen", "Cannot write %s.", filename);
end
cleanup = onCleanup(@() fclose(fid));
fprintf(fid, "%s", html);
 
d = dir(filename);
fprintf("Wrote %s (%.0f KB, %d routes)\n", filename, d(1).bytes / 1024, k);
end