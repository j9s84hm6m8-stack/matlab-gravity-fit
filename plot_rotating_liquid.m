function plot_rotating_liquid
% 旋转液体实验的最小二乘拟合。使用 MATLAB R2020a 或更新版本。

% 原始转速单位为转/秒，距离单位为厘米。
nHeight = [1.10 1.30 1.49 1.70 1.89 2.07 2.30 2.40];
heightCm = [0.90 1.10 1.30 1.70 2.30 2.80 3.55 4.10];
nLaser = [0.55 0.67 0.80 1.00 1.11 1.20 1.30 1.42];
spotCm = [1.85 2.70 3.80 6.10 7.50 9.60 10.70 12.90];
screenCm = 21.50;
liquidCm = 3.40;
% 反射光线偏转角为液面切线倾角的两倍。
tangent = tan(0.5 * atan(spotCm / (screenCm - liquidCm)));

preferredFonts = {'Microsoft YaHei', 'PingFang SC', 'Noto Sans CJK SC', ...
    'Noto Sans SC', 'SimHei'};
availableFonts = preferredFonts(ismember(preferredFonts, listfonts));
fontName = get(groot, 'defaultAxesFontName');
if ~isempty(availableFonts)
    fontName = availableFonts{1};
end

fig = figure('Color', 'w', 'Position', [100 100 1120 510]);
annotation(fig, 'textbox', [0.06 0.90 0.88 0.08], ...
    'String', '旋转液体测重力加速度', 'FontName', fontName, ...
    'FontSize', 20, 'FontWeight', 'bold', 'LineStyle', 'none', 'Interpreter', 'none', ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');

left = axes(fig, 'Units', 'normalized', 'Position', [0.105 0.235 0.365 0.595]);
[heightSlope, measured, fitted] = drawFit(left, nHeight.^2, heightCm, ...
    '液面高度差法', '液面高度差 Δh (cm)', 'Δh', 4, fontName);
xlim(left, [0.82 6.10]);
ylim(left, [0.45 4.52]);
xticks(left, 1:6);
yticks(left, 1:4);

right = axes(fig, 'Units', 'normalized', 'Position', [0.600 0.235 0.365 0.595]);
laserSlope = drawFit(right, nLaser.^2, tangent, ...
    '激光斜率法', '液面切线斜率 tan θ', 'tan θ', 5, fontName);
xlim(right, [0.16 2.15]);
ylim(right, [0.025 0.355]);
xticks(right, 0.5:0.5:2.0);
yticks(right, 0.05:0.05:0.35);
ytickformat(right, '%.2f');

key = axes(fig, 'Units', 'normalized', 'Position', [0.30 0.045 0.40 0.075], ...
    'XLim', [0 1], 'YLim', [0 1], 'Visible', 'off');
hold(key, 'on');
scatter(key, 0.16, 0.5, 36, measured.CData, 'filled');
text(key, 0.205, 0.5, '实测数据', 'FontName', fontName, 'FontSize', 10);
plot(key, [0.51 0.61], [0.5 0.5], 'Color', fitted.Color, 'LineWidth', fitted.LineWidth);
text(key, 0.645, 0.5, '最小二乘拟合', 'FontName', fontName, 'FontSize', 10);
hold(key, 'off');

% 容器半径由原记录逐点计算所用的系数反推。高度差斜率需换算成米。
radiusM = 0.0600;
gHeight = 2 * pi^2 * radiusM^2 / (heightSlope / 100);
gLaser = 4 * pi^2 * radiusM / (sqrt(2) * laserSlope);
fprintf('g (height): %.6f m/s^2\n', gHeight);
fprintf('g (laser): %.6f m/s^2\n', gLaser);

output = fullfile(fileparts(mfilename('fullpath')), ...
    '旋转液体测重力加速度_最小二乘拟合_MATLAB');
padding = {};
if ~verLessThan('matlab', '25.1')
    padding = {'Padding', 'figure'};
end
exportgraphics(fig, [output '.png'], 'Resolution', 300, padding{:});
exportgraphics(fig, [output '.pdf'], 'ContentType', 'vector', padding{:});
end

function [slope, measured, fitted] = drawFit(ax, x, y, panelTitle, yLabel, symbol, digits, fontName)
% 一次多项式最小二乘拟合，保留截距。
coefficients = polyfit(x, y, 1);
slope = coefficients(1);
intercept = coefficients(2);
residuals = y - polyval(coefficients, x);
rSquared = 1 - sum(residuals.^2) / sum((y - mean(y)).^2);

blue = [23 77 114] / 255;
orange = [172 73 37] / 255;
ink = [27 42 57] / 255;
fitX = [min(x) max(x)];
fitted = plot(ax, fitX, polyval(coefficients, fitX), 'Color', orange, 'LineWidth', 2);
hold(ax, 'on');
measured = scatter(ax, x, y, 36, blue, 'filled', 'MarkerEdgeColor', 'w', 'LineWidth', 0.7);
hold(ax, 'off');
set(ax, 'FontName', fontName, 'FontSize', 10, 'Box', 'off', ...
    'XColor', ink, 'YColor', ink, 'YGrid', 'on', 'XGrid', 'off', 'GridAlpha', 0.16);
title(ax, panelTitle, 'FontName', fontName, 'FontSize', 13, 'Color', ink, 'Interpreter', 'none');
xlabel(ax, '转速平方 n² (s⁻²)', 'FontName', fontName, 'Color', ink, 'Interpreter', 'none');
axisLabel = ylabel(ax, yLabel, 'FontName', fontName, 'Color', ink, 'Interpreter', 'none');
set(axisLabel, 'Units', 'normalized', 'Position', [-0.145 0.5 0], ...
    'HorizontalAlignment', 'center', 'VerticalAlignment', 'middle');

operator = '+';
if intercept < 0
    operator = '−';
end
format = sprintf('%%s = %%.%df n² %%s %%.%df', digits, digits);
equation = sprintf(format, symbol, slope, operator, abs(intercept));
statistics = sprintf('R² = %.4f', rSquared);
text(ax, 0.045, 0.93, {equation, statistics}, 'Units', 'normalized', ...
    'VerticalAlignment', 'top', 'FontName', 'DejaVu Sans', 'FontSize', 12, ...
    'Color', ink, 'BackgroundColor', 'w', 'Interpreter', 'none');
fprintf('%s: slope=%.10f, intercept=%.10f, R^2=%.10f\n', ...
    panelTitle, slope, intercept, rSquared);
end
