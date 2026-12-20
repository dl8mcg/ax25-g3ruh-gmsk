function GMSK_LUT()
%% ===================================================================
%% GMSK Gaussian Minimum Shift Keying - DL8MCG Jan. 2026 to Dec. 2026
close all; clear all;

%% -------------------------------------------------
% Parameter
bt = 0.5;
span = 3;
sps = 4;
interp_factor = 2;
Rb = 9600;
fs = Rb * sps * interp_factor;
fprintf('Sample Rate = %d Hz\n', fs);

%% -------------------------------------------------
% Gaussian Filter
b = gaussdesign_oct(bt, span, sps);     % octave / matlab gaussdesign
%b = gaussdesign(bt, span, sps);        % matlab gaussdesign
n = sps;

%% -------------------------------------------------
% Bitfolgen (Zentrum = 3. Bit)
bit_sequences = {
    [1 0 0 0 0], ...
    [1 0 0 0 1], ...
    [1 0 0 1 0], ...
    [1 0 0 1 1], ...
    [1 0 1 0 0], ...
    [1 0 1 0 1], ...
    [1 0 1 1 0], ...
    [1 0 1 1 1]
};

lut_titles = {'000','001','010','011','100','101','110','111'};

%% -------------------------------------------------
% Faltung + Interpolation
lut_data = cell(1,8);
for k = 1:8
    lut_data{k} = convolve(n, bit_sequences{k}, b);
end

%% -------------------------------------------------
% LUT-Bereich
symbol_offset = 2; % drittes Bit
lut_len = sps * interp_factor;
lut_start = round((span + symbol_offset - 0.5) * sps * interp_factor) + 1;
lut_end = lut_start + lut_len - 1;
fprintf('LUT length = %d samples\n', lut_end - lut_start + 1);

%% -------------------------------------------------
% Plotparameter
lut_height = 1;

%% -------------------------------------------------
% Figure 1: alle LUTs als Subplots
figure(1); clf;
for k = 1:8
    subplot(4,2,k); hold on;
    plot(lut_data{k}, 'b', 'LineWidth', 1.5);

    rectangle('Position',[lut_start,0,lut_len,lut_height], ...
          'EdgeColor', [1 0.1 0.1], 'LineWidth', 0.8, ...
          'FaceColor', 'none');

    grid on; ylim([0 1]);
    title(['LUT ' lut_titles{k}]);
    xlabel('Sample');
    ylabel('Amplitude');
end

axes('Position',[0 0 1 1],'Visible','off');
text(0.5, 0.98, ['GMSK Lookup Table   BT = ' num2str(bt)], ...
     'HorizontalAlignment','center', ...
     'FontSize', 14, 'FontWeight', 'bold');

%% -------------------------------------------------
% LUT abspeichern
folder = fileparts(mfilename('fullpath'));

for k = 1:8
    filename = fullfile(folder, ['LUT' lut_titles{k} '.dac']);
    fd = fopen(filename, 'w+');

    for i = lut_start:lut_end
        fprintf(fd,'%4.0f, ', round(lut_data{k}(i) * 255));    % uint
        %fprintf(fd, '%.9f, ', lut_data{k}(i) - 0.5);           % float
    end

    fclose(fd);
end

end % Ende der Hauptfunktion GMSK_LUT


%% =================================================
% Lokale Funktionen
% MATLAB und Octave kompatibel

%% -------------------------------------------------
% Gaussian Filter
function b = gaussdesign_oct(bt, span, sps)

    % Zeitachse in Symbolzeiten (wie MATLAB)
    t = -span/2 : 1/sps : span/2;

    % Korrekte Alpha-Definition
    % (aus bt = B*Ts abgeleitet)
    alpha = pi * bt * sqrt(2 / log(2));

    % Gauss-Impulsantwort
    b = exp(-(alpha * t).^2);

    % Normalisierung
    b = b / sum(b);

end


%% -------------------------------------------------
% Datensequenz erzeugen
function data = datasequencer(n, x1)

    data = reshape(ones(n,1)*x1,1,length(x1)*n);

end


%% -------------------------------------------------
% Interpolation
function y2 = interpolate(y)

    x = 1:length(y);
    z = 0.5:0.5:length(y);
    y2 = interp1(x,y,z,'spline');

end


%% -------------------------------------------------
% Faltung und Interpolation
function y2 = convolve(n, x1, b)

    data = datasequencer(n, x1);
    y = conv(b, data);
    y2 = interpolate(y);

end
