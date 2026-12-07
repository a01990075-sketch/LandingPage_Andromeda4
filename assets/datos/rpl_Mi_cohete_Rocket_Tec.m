%% Rocket Physics Lab Sinaloa - simulación de "Mi cohete Rocket Tec"
% Rocket Tec (combustible sólido) · generado el 6 de diciembre de 2026
% Metodología: Física -> Matemáticas -> Computación
%
% Resuelve el mismo modelo que RPL con una simplificación: el coeficiente de
% arrastre del cohete es constante, Cd = 1.041 (el promedio de RPL en la fase II).
% Si el script funciona bien, debe dar aproximadamente:
%   apogeo           = 49.3 m a los 3.73 s
%   velocidad máxima = 26.2 m/s
%   aterrizaje       = 4.1 m/s a los 15.9 s
% (RPL, con Cd variable, predice 51.9 m de apogeo.)
%
% Requiere MATLAB R2016b o más reciente (funciones locales al final del script).

clear; clc; close all;

%% 1. FÍSICA: datos del cohete, del sitio y de la propulsión
p.g       = 9.80665;                  % m/s^2
p.R       = 287.053;                  % J/(kg K), constante del aire
p.h_sitio = 31;                     % m sobre el nivel del mar
p.T0      = 30 + 273.15;             % K, temperatura en el suelo
p.P0      = 100953.1;               % Pa, presión en el suelo

p.m_seca  = 0.0408;                % kg, cohete sin motor
p.d       = 0.028;                 % m, diámetro
p.A       = pi*p.d^2/4;               % m^2, área frontal
p.Cd      = 1.041;                  % coeficiente de arrastre (constante)
p.guia    = 0.9;                   % m, largo de la guía

% Paracaídas
p.tiene_paracaidas = true;
p.Cdp = 0.754;  p.Ap = 0.0636;   % Cd y área plana del paracaídas
p.paracaidas = false;                 % cambia a true cuando se abre

% Motor Estes A10-3T (empuje promedio constante de 1.77 N durante 1.06 s; masas: 8 g y 3 g de propelente)
p.agua    = false;
p.t_tab   = [0 1.06];   % s
p.T_tab   = [1.77 1.77];   % N
p.m_tab   = [8 8]/1000;   % kg, masa del motor
p.t_b     = p.t_tab(end);             % s, fin del empuje
p.retardo = 3;                       % s, retardo hasta la eyección

%% 2. MATEMÁTICAS: el modelo
%   ds/dt = v                      (s = estado: posición sobre la plataforma)
%   dv/dt = (T(t) - D)/m(t) - g,      D = 1/2*rho(s)*v*|v|*Cd*A  (+ paracaídas)
%   rho(s) = P(s)/(R*T(s)),           T(s) = T0 - 0.0065*s
%   T(t) y m(t): interpolación lineal de la tabla del motor
% Todo está en la función "derivadas" al final del script.

%% 3. COMPUTACIÓN: integración numérica con Runge-Kutta 4
r = simular(p, @paso_rk4, [], false);

fprintf('--- Resultados (RK4) ---\n');
fprintf('Fin del empuje:   %.3f s\n', r.t_b);
fprintf('Velocidad máxima: %.1f m/s\n', max(r.v));
fprintf('Apogeo:           %.1f m a los %.2f s\n', r.s_apogeo, r.t_apogeo);
if ~isnan(r.t_par), fprintf('Paracaídas:       se abre a los %.2f s\n', r.t_par); end
fprintf('Aterrizaje:       %.1f m/s a los %.1f s\n', r.v_suelo, r.t_suelo);

%% 4. Gráficas por fases
figure('Name', 'Vuelo por fases', 'Color', 'w');
subplot(3,1,1); plot(r.t, r.s, 'LineWidth', 1.5); grid on; ylabel('Posición s (m)');
title('Fase I Despegue - MaxQ · Fase II MaxQ - Apogeo · Fase III Apogeo - Separación · Fase IV Recuperación'); sombrear_fases(r);
subplot(3,1,2); plot(r.t, r.v, 'LineWidth', 1.5); grid on; ylabel('Velocidad (m/s)'); sombrear_fases(r);
subplot(3,1,3); plot(r.t, r.a, 'LineWidth', 1.5); grid on; ylabel('Aceleración (m/s^2)');
xlabel('Tiempo (s)'); sombrear_fases(r);

% Acercamiento al ascenso (fases I a III), donde todo cambia rápido
figure('Name', 'Ascenso', 'Color', 'w');
t_zoom = min(r.t(end), 1.5*r.t_apogeo + 0.5);
subplot(3,1,1); plot(r.t, r.s, 'LineWidth', 1.5); grid on; ylabel('Posición s (m)'); xlim([0 t_zoom]);
title('Ascenso'); sombrear_fases(r);
subplot(3,1,2); plot(r.t, r.v, 'LineWidth', 1.5); grid on; ylabel('Velocidad (m/s)'); xlim([0 t_zoom]); sombrear_fases(r);
subplot(3,1,3); plot(r.t, r.a, 'LineWidth', 1.5); grid on; ylabel('Aceleración (m/s^2)'); xlim([0 t_zoom]);
xlabel('Tiempo (s)'); sombrear_fases(r);

%% 5. Método numérico: Euler contra RK4 (solo el ascenso)
pasos = [0.0005 0.001 0.002 0.005 0.01 0.02 0.05];
ref = simular(p, @paso_rk4, [], true);
sE = zeros(size(pasos));  sR = zeros(size(pasos));
for i = 1:numel(pasos)
    rE = simular(p, @paso_euler, pasos(i), true);  sE(i) = rE.s_apogeo;
    rR = simular(p, @paso_rk4,   pasos(i), true);  sR(i) = rR.s_apogeo;
end
figure('Name', 'Convergencia', 'Color', 'w');
loglog(pasos, abs(sE - ref.s_apogeo) + eps, 'o-', pasos, abs(sR - ref.s_apogeo) + eps, 's-', 'LineWidth', 1.5);
grid on; xlabel('\Delta t (s)'); ylabel('error en s_{max} (m)');
legend('Euler', 'RK4', 'Location', 'northwest');
disp(table(pasos(:), sE(:), sR(:), 'VariableNames', {'dt', 's_Euler', 's_RK4'}));

%% ===================== Funciones locales =====================

function r = simular(p, paso, dt_fijo, hasta_apogeo)
% Integra el vuelo. paso: @paso_rk4 o @paso_euler. dt_fijo = [] usa paso variable.
    t = 0;
    if p.agua
        y = [0; 0; p.Vw0; p.rho0*(p.V_botella - p.Vw0)];   % [s; v; Vw; m_aire]
    else
        y = [0; 0];                                          % [s; v]
    end
    [dy, activo] = derivadas(t, y, p);
    r.t = 0;  r.s = 0;  r.v = 0;  r.a = dy(2);
    r.t_b = NaN;  r.t_apogeo = NaN;  r.s_apogeo = 0;  r.t_par = NaN;
    r.t_suelo = NaN;  r.v_suelo = NaN;
    despego = false;
    while t < 600
        if isempty(dt_fijo)
            if activo
                if p.agua, dt = 5e-5; else, dt = 5e-4; end   % el empuje cambia rápido
            elseif p.paracaidas
                dt = 0.01;
            else
                dt = 2e-3;
            end
        else
            dt = dt_fijo;
        end
        y_nuevo = paso(@derivadas, t, y, dt, p);
        if y_nuevo(1) <= 0 && ~despego                       % aún en la plataforma
            y_nuevo(1) = 0;  y_nuevo(2) = max(y_nuevo(2), 0);
        end
        t = t + dt;
        if y_nuevo(1) > 0.001, despego = true; end
        [dy, activo_nuevo] = derivadas(t, y_nuevo, p);
        if activo && ~activo_nuevo && isnan(r.t_b), r.t_b = t; end          % fin de la fase I
        if despego && isnan(r.t_apogeo) && y(2) > 0 && y_nuevo(2) <= 0     % fin de la fase II
            r.t_apogeo = t;  r.s_apogeo = y_nuevo(1);
            if p.agua && p.tiene_paracaidas, p.paracaidas = true; r.t_par = t; end
        end
        if ~p.agua && p.tiene_paracaidas && p.retardo > 0 && ~p.paracaidas && t >= p.t_b + p.retardo
            p.paracaidas = true;  r.t_par = t;                % eyección del motor
        end
        activo = activo_nuevo;
        y = y_nuevo;
        r.t(end+1) = t;  r.s(end+1) = max(y(1), 0);  r.v(end+1) = y(2);  r.a(end+1) = dy(2);
        if hasta_apogeo && ~isnan(r.t_apogeo), break; end
        if despego && y(1) <= 0 && y(2) < 0                  % aterrizaje
            r.t_suelo = t;  r.v_suelo = abs(y(2));
            break
        end
        if ~despego && t > 5, break; end                     % nunca despegó
    end
end

function [dydt, activo] = derivadas(t, y, p)
% f(t, y): derivadas del estado. activo = hay empuje.
    s = y(1);  v = y(2);
    [rho, Pa] = atmosfera(max(s, 0), p);
    if p.agua
        [T, dVw, dma, m_prop, activo] = empuje_agua(y(3), y(4), Pa, p);
    else
        activo = t < p.t_b;
        if activo, T = interp1(p.t_tab, p.T_tab, t); else, T = 0; end
        m_prop = interp1(p.t_tab, p.m_tab, min(t, p.t_b));
    end
    m = p.m_seca + m_prop;
    CdA = p.Cd*p.A;
    if p.paracaidas, CdA = CdA + p.Cdp*p.Ap; end
    D = 0.5*rho*v*abs(v)*CdA;                                % arrastre
    a = (T - D)/m - p.g;                                     % segunda ley de Newton
    if s <= 0 && v <= 0 && a < 0, a = 0; end                % sobre la plataforma
    if p.agua
        dydt = [v; a; dVw; dma];
    else
        dydt = [v; a];
    end
end

function [rho, P] = atmosfera(s, p)
% Atmósfera estándar ajustada a la temperatura del sitio.
    T = max(p.T0 - 0.0065*s, 150);
    P = p.P0*(T/p.T0)^(p.g/(p.R*0.0065));
    rho = P/(p.R*T);
end

function y_nuevo = paso_euler(f, t, y, dt, p)
    y_nuevo = y + dt*f(t, y, p);
end

function y_nuevo = paso_rk4(f, t, y, dt, p)
    k1 = f(t,        y,           p);
    k2 = f(t + dt/2, y + dt/2*k1, p);
    k3 = f(t + dt/2, y + dt/2*k2, p);
    k4 = f(t + dt,   y + dt*k3,   p);
    y_nuevo = y + dt/6*(k1 + 2*k2 + 2*k3 + k4);
end

function sombrear_fases(r)
% Sombrea las cuatro fases del vuelo en la gráfica actual.
    t_fin = r.t(end);
    if isnan(r.t_par)
        f = [0 r.t_b; r.t_b r.t_apogeo; r.t_apogeo t_fin; NaN NaN];
    elseif r.t_par < r.t_apogeo
        f = [0 r.t_b; r.t_b r.t_par; NaN NaN; r.t_par t_fin];
    else
        f = [0 r.t_b; r.t_b r.t_apogeo; r.t_apogeo r.t_par; r.t_par t_fin];
    end
    numeros = {'I', 'II', 'III', 'IV'};
    colores = [0.88 0.44 0.11; 0 0.22 0.65; 0.36 0.38 0.44; 0.11 0.48 0.24];
    yl = ylim;  hold on;
    for k = 1:4
        if any(isnan(f(k,:))) || f(k,2) <= f(k,1), continue; end
        h = patch([f(k,1) f(k,2) f(k,2) f(k,1)], [yl(1) yl(1) yl(2) yl(2)], colores(k,:), ...
                  'FaceAlpha', 0.12, 'EdgeColor', 'none', 'HandleVisibility', 'off');
        uistack(h, 'bottom');
        xl = xlim;
        if f(k,2) - f(k,1) > 0.05*(xl(2) - xl(1))         % rotular solo si cabe
            text(f(k,1), yl(2), [' Fase ' numeros{k}], 'VerticalAlignment', 'top', 'FontSize', 8);
        end
    end
    ylim(yl);  hold off;
end
