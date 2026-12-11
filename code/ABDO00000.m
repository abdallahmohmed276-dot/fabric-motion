clear; clc; close all;
v_mpm  = 10;
t_f    = 0.5;
R0     = 150;
Rc     = 38;
rc     = 45;
sh     = 60;
xU     = -900;
xR     = 900;
xG1    = -480;
xG2    = 480;
rG     = 38;      % guide roller radius [mm]
yFab   = 900;     % fabric height inside inspection chamber [mm]
nFrames = 400;    % animation frames
pauseT = 0.02;    % seconds between frames

%% ------------------ Design checks ------------------
if Rc + rc <= sh
    warning('Roll falls between the cradle rollers: need Rcore + rc > sh (now %d <= %d).', Rc+rc, sh);
end

if sh <= rc
    warning('Cradle rollers overlap: need sh > rc.');
end

%% ------------------ Kinematics ------------------
v  = v_mpm*1000/60;                 % fabric speed [mm/s]
L  = pi*(R0^2 - Rc^2)/t_f;          % fabric on a full roll [mm]
T  = L/v;                           % time to transfer the whole roll [s]
tt = linspace(0, T, 20000);
s  = v*tt;                          % fabric length moved [mm]

Ru = sqrt(max(R0^2 - t_f*s/pi, Rc^2));   % unwind roll radius
Rr = sqrt(Rc^2 + t_f*s/pi);              % rewind roll radius
wu = v./Ru; wr = v./Rr;                  % roll angular speed [rad/s]
wc = v/rc;                               % cradle roller angular speed [rad/s] (constant, no slip)
thU = cumtrapz(tt, wu); thR = cumtrapz(tt, wr); thC = wc*tt;

% Roll centre height: roll rests in the V between the two rollers
ycr = yFab - R0 - sqrt((R0+rc)^2 - sh^2);     % cradle roller axis height (fixed)
ycU = ycr + sqrt((Ru+rc).^2 - sh^2);          % unwind roll centre height
ycR = ycr + sqrt((Rr+rc).^2 - sh^2);          % rewind roll centre height

fprintf('Fabric speed            : %.1f m/min (%.1f mm/s)\n', v_mpm, v);
fprintf('Fabric on full roll     : %.1f m  ->  %.1f min per roll\n', L/1000, T/60);
fprintf('Cradle roller speed     : %.1f rpm (constant)\n', wc*60/(2*pi));
fprintf('Roll speed              : %.1f rpm (full) -> %.1f rpm (core)\n', ...
        v/R0*60/(2*pi), v/Rc*60/(2*pi));
fprintf('Roll-top height swing: %.0f mm (unwind)\n', (ycU(1)+Ru(1)) - (ycU(end)+Ru(end)));

%% ------------------ Animation ------------------
fig = figure('Color','w','Name','Fabric motion','Position',[100 100 1200 520]);
ax = axes(fig); hold(ax,'on'); axis(ax,'equal'); grid(ax,'on');
xlim(ax,[-1300 1300]); ylim(ax,[0 1150]);
xlabel(ax,'x [mm]  (flow direction \rightarrow)'); ylabel(ax,'y [mm]');

% static parts: chamber outline, guide rollers, base
rectangle(ax,'Position',[-400 718 800 400],'EdgeColor',[.3 .3 .3],'LineStyle','--');
text(ax,0,1090,'Inspection chamber','HorizontalAlignment','center','Color',[.3 .3 .3]);
plot(ax,[-1300 1300],[100 100],'-','Color',[.45 .1 .65],'LineWidth',3);
for xg = [xG1 xG2]
    [cx,cy] = circ(xg, yFab-rG, rG);
    fill(ax,cx,cy,[.1 .8 .1],'EdgeColor','k');
end

% cradle rollers (static positions, rotating marks)
cxs = [xU-sh xU+sh xR-sh xR+sh];
hCr = gobjects(1,4); hCrM = gobjects(1,4);
for k = 1:4
    [cx,cy] = circ(cxs(k), ycr, rc);
    hCr(k) = fill(ax,cx,cy,[.25 .25 .28],'EdgeColor','k');
    hCrM(k) = plot(ax,[cxs(k) cxs(k)],[ycr ycr],'w-','LineWidth',2);
end

% rolls
hU  = fill(ax,0,0,[.9 .45 .05],'EdgeColor','k');  hUm = plot(ax,[0 0],[0 0],'k-','LineWidth',2);
hR  = fill(ax,0,0,[.9 .45 .05],'EdgeColor','k');  hRm = plot(ax,[0 0],[0 0],'k-','LineWidth',2);
hFab = plot(ax,[0 0],[0 0],'-','Color',[.2 .5 .9],'LineWidth',3);
hDots = plot(ax,nan,nan,'o','MarkerFaceColor','r','MarkerEdgeColor','r','MarkerSize',5);
hTxt = title(ax,'');

Lseg = xG2 - xG1;  spacing = 100;  nd = ceil(Lseg/spacing);
idx = round(linspace(1, numel(tt), nFrames));
for f = 1:numel(idx)
    i = idx(f);
    % rolls
    [cx,cy] = circ(xU, ycU(i), Ru(i));  set(hU,'XData',cx,'YData',cy);
    [cx,cy] = circ(xR, ycR(i), Rr(i));  set(hR,'XData',cx,'YData',cy);
    aU = pi/2 - thU(i); aR = pi/2 - thR(i);        % clockwise
    set(hUm,'XData',xU+[0 Ru(i)*cos(aU)],'YData',ycU(i)+[0 Ru(i)*sin(aU)]);
    set(hRm,'XData',xR+[0 Rr(i)*cos(aR)],'YData',ycR(i)+[0 Rr(i)*sin(aR)]);
    % cradle roller marks (counter-clockwise)
    aC = pi/2 + thC(i);
    for k = 1:4
        set(hCrM(k),'XData',cxs(k)+[0 rc*cos(aC)],'YData',ycr+[0 rc*sin(aC)]);
    end
    % fabric path: roll top -> G1 -> G2 -> roll top
    set(hFab,'XData',[xU xG1 xG2 xR],'YData',[ycU(i)+Ru(i) yFab yFab ycR(i)+Rr(i)]);
    % moving marks on the inspected span
    xd = xG1 + mod((0:nd-1)*spacing + s(i), Lseg);
    set(hDots,'XData',xd,'YData',yFab*ones(size(xd))+4);
    set(hTxt,'String',sprintf(['t = %5.1f s   fabric moved = %6.2f m   unwind R = %5.1f mm (%4.1f rpm)' ...
        '   rewind R = %5.1f mm (%4.1f rpm)   cradle = %4.1f rpm'], ...
        tt(i), s(i)/1000, Ru(i), wu(i)*60/(2*pi), Rr(i), wr(i)*60/(2*pi), wc*60/(2*pi)));
    drawnow; pause(pauseT);
end

%% ------------------ Result plots ------------------
figure('Color','w','Name','Speeds and radii','Position',[120 120 900 600]);
subplot(2,1,1);
plot(tt/60, wu*60/(2*pi), 'LineWidth',1.8); hold on;
plot(tt/60, wr*60/(2*pi), 'LineWidth',1.8);
plot([0 T/60],wc*60/(2*pi)*[1 1],'--','LineWidth',1.5);
grid on; xlabel('time [min]'); ylabel('rpm'); legend('Unwind roll','Rewind roll','Cradle roller','Location','best');
title(sprintf('Fabric speed constant at %.1f m/min', v_mpm));
subplot(2,1,2);
plot(tt/60, Ru, 'LineWidth',1.8); hold on; plot(tt/60, Rr, 'LineWidth',1.8);
grid on; xlabel('time [min]'); ylabel('roll radius [mm]'); legend('Unwind','Rewind','Location','best');

%% ------------------ Local function ------------------
function [x,y] = circ(cx, cy, r)
    a = linspace(0, 2*pi, 60);
    x = cx + r*cos(a);
    y = cy + r*sin(a);
end
