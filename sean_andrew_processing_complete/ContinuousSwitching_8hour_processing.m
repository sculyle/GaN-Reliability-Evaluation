%% File import
% file = 'C:\Users\sculy\OneDrive - Texas Tech University\TTU Year 4\Capstone Lab\gan_matlab\GaN_2.tdms';
file = 'F:\GaN_4.tdms';

fs = 50000;               % sample rate (Hz)
hoursToShow = 8;          % first N hours to view
desiredPoints = 3e6;      % target points for plotting

%% Read metadaat
info = tdmsinfo(file);
CL = info.ChannelList;

%% Find the group with the most samples
[~, idxMax] = max(CL.NumSamples);
targetGroup = CL.ChannelGroupName(idxMax);
mask = (CL.ChannelGroupName == targetGroup);
chanNames = CL.ChannelName(mask);
numChan   = numel(chanNames);

%% Find 8 hour sample window
samplesToShow = fs * hoursToShow * 3600;
N = CL.NumSamples(idxMax);

startIdx    = 1;
endIdx      = min(N, samplesToShow);
totalWindow = endIdx - startIdx + 1;

%% Compute stride to get number of poings (3M) to downsample if file size too large)
stride = ceil(totalWindow / desiredPoints);
fprintf('Using stride = %d  (Approx %.2f million points)\n', ...
        stride, totalWindow / stride / 1e6);

t_ds = (startIdx:stride:endIdx)' / fs; % create time vector
data_ds = zeros(length(t_ds), numChan); % create data vector for that time


%% Read TDMS Channels - downsample necessary when file size is too large

for k = 1:numChan
    cname = char(chanNames(k));
    gname = char(targetGroup);

    fprintf('Reading channel %d/%d: %s\n', k, numChan, cname);

    y = tdmsread(file, ...
                 'ChannelGroupName', gname, ...
                 'ChannelNames', {cname});

    if iscell(y) % Unwrap vectors if vector type
        y = y{1};
    end
    if istable(y) % Unwrap table if table type
        y = y{:,1};
    end

    y = y(:); % Convert all to vector type
    data_ds(:,k) = y(startIdx:stride:endIdx); % Downsample data when file size >5GB
end


%% Plot all channels

figure;
h = plot(t_ds, data_ds, 'LineWidth', 1.2);   % get line handles
grid on;
xlabel('Time (s)');
ylabel('Amplitude');
title('GaN Test — All Channels');

legend(chanNames, 'Interpreter','none','Location','best');

% --- dashed V_G line ---
idxVG = find(strcmpi(chanNames, "V_G"));
if ~isempty(idxVG)
    h(idxVG).LineStyle = '-';
    h(idxVG).LineWidth = 1.8;
end


%% Plot each channel individually
for k = 1:numChan
    figure;
    plot(t_ds, data_ds(:,k), 'LineWidth', 1.4);
    grid on;
    xlabel('Time (s)');
    ylabel(chanNames{k});
    title(sprintf('%s — GaN Test', chanNames{k}));
end

assert(exist('data_ds','var')==1 && exist('t_ds','var')==1);



%% Apply Scale Factors

scaleFactors = [257, 3.7, 10];

if numel(scaleFactors) < numChan %
    scaleFactors(end+1:numChan) = 1;
elseif numel(scaleFactors) > numChan
    scaleFactors = scaleFactors(1:numChan);
end
scaleFactors = reshape(scaleFactors,1,[]);

data_scaled = (data_ds .* scaleFactors)+0.6;


%% Plot all channels with scaled values

figure;
h2 = plot(t_ds, data_scaled, 'LineWidth', 1.2);
grid on;
xlabel('Time (s)');
ylabel('Amplitude (scaled)');
title('GaN Test — All Channels (scaled)');
legend(chanNames, 'Interpreter','none','Location','best');

% dashed V_G here also
if ~isempty(idxVG)
    h2(idxVG).LineStyle = '-';
    h2(idxVG).LineWidth = 1.8;
end


%% Plot scaled individual channels
for k = 1:size(data_scaled,2)
    figure;
    plot(t_ds, data_scaled(:,k), 'LineWidth', 1.4);
    grid on;
    xlabel('Time (s)');
    ylabel(sprintf('%s (scaled)', chanNames{k}));
    title(sprintf('%s — GaN Test (scaled)', chanNames{k}));
end


%% Save data as png's and powerpoints

outDir   = fullfile(pwd, 'ppt_exports');
if ~exist(outDir,'dir'), mkdir(outDir); end
pptFile  = fullfile(outDir, sprintf('GaN_Test_Slides_%s.pptx', datestr(now,'yyyymmdd_HHMMSS')));

% 1) Collect figures in creation order (oldest first)
figs = sort(findall(0,'Type','figure'), 'ascend');

% 2) Save each figure to PNG
pngFiles = strings(numel(figs),1);
for i = 1:numel(figs)
    f = figs(i);
    pngFiles(i) = string(fullfile(outDir, sprintf('fig_%02d.png', i)));
    try
        exportgraphics(f, pngFiles(i), 'Resolution', 220, 'BackgroundColor','white');
    catch
        set(f, 'PaperPositionMode','auto');
        print(f, pngFiles(i), '-dpng', '-r220');
    end
end

% Determine if Report Generator is available
useReportGen = (exist('mlreportgen.ppt.Presentation','class') == 8);


%C

if useReportGen
    try
        import mlreportgen.ppt.*
        ppt = Presentation(pptFile);
        open(ppt);

        % ---- Title Slide ----
        s1 = add(ppt, 'Title Slide');
        replace(s1, 'Title', 'GaN Test — TDMS Analysis');
        replace(s1, 'Subtitle', sprintf('%s\nGroup: %s\nFile: %s', ...
                 datestr(now), char(targetGroup), file));

        % ---- One slide per figure ----
        for i = 1:numel(pngFiles)
            s = add(ppt, 'Title and Content');
            replace(s, 'Title', sprintf('GaN Test — Figure %d', i));
            pic = Picture(char(pngFiles(i)));
            replace(s, 'Content', pic);
        end

        close(ppt);
        fprintf('PowerPoint created with Report Generator:\n  %s\n', pptFile);

    catch ME
        warning('Report Generator failed: %s. Falling back to COM...', ME.message);
        useReportGen = false;
    end
end


if ~useReportGen
    try
        ppApp = actxserver('PowerPoint.Application');
        ppApp.Visible = true;
        pres = invoke(ppApp.Presentations, 'Add', true);

        invoke(pres, 'SaveAs', pptFile);

        % ---- Title Slide (ppLayoutTitle = 1) ----
        slide = invoke(pres.Slides, 'Add', pres.Slides.Count+1, 1);
        slide.Shapes.Title.TextFrame.TextRange.Text = 'GaN Test — TDMS Analysis';
        slide.Shapes.Item(2).TextFrame.TextRange.Text = ...
            sprintf('%s\nGroup: %s\nFile: %s', datestr(now), char(targetGroup), file);

        % ---- Slides for each figure ----
        for i = 1:numel(pngFiles)
            slide = invoke(pres.Slides, 'Add', pres.Slides.Count+1, 12);
            invoke(slide.Shapes, 'AddPicture', char(pngFiles(i)), false, true, 0, 0, 960, 540);
        end

        invoke(pres, 'Save');
        invoke(pres, 'Close');
        invoke(ppApp, 'Quit');
        fprintf('PowerPoint created via COM:\n  %s\n', pptFile);

    catch ME2
        warning('COM PowerPoint automation failed: %s', ME2.message);
        fprintf('PNGs saved here (insert manually if needed):\n  %s\n', outDir);
    end
end

disp(['DONE. PPT saved at: ' pptFile]);
