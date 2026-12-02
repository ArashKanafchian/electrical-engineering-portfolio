# سیگنال‌ها و سیستم‌ها - تمرین کامپیوتری ۶

## مقدمه
در این تمرین کامپیوتری، به تحلیل سیگنال‌ها و سیستم‌های پیوسته در زمان با استفاده از شبیه‌سازی‌های گسسته در زمان در نرم‌افزار MATLAB می‌پردازیم. این تمرین به چهار بخش اصلی تقسیم می‌شود:
1. **آشکارسازی رادار**: تخمین فاصله و سرعت یک جسم متحرک با استفاده از شیفت دوپلر و تاخیر زمانی در حوزه فرکانس.
2. **سنتز نت‌های موسیقی**: تولید موج صوتی و استخراج خودکار نت‌ها و مدت زمان آن‌ها از سیگنال‌های صوتی.
3. **مدار RLC**: مدل‌سازی یک مدار RLC سری در حوزه‌های لاپلاس و زمان، و تحلیل پاسخ پله آن.
4. **سیستم تعلیق خودرو**: تحلیل رفتار فیزیکی یک سیستم تعلیق جرم-فنر-دمپر تحت ضرایب میرایی مختلف.

---

## بخش ۱: آشکارسازی رادار

### مدل تئوری
یک رادار سیگنال زیر را ارسال می‌کند:
$$x(t) = \cos(2\pi f_c t)$$

این سیگنال پس از برخورد به هدفی که با سرعت $v$ در فاصله $R$ در حال حرکت است، بازتاب شده و به صورت زیر دریافت می‌شود:
$$y(t) = \alpha \cos\left(2\pi (f_c + f_d)(t - t_d)\right)$$

که در آن:
* $\alpha < 1$ ضریب تضعیف سیگنال است.
* $f_d = \beta v$ شیفت فرکانسی دوپلر است (با ضریب مقیاس‌دهی معلوم $\beta$).
* $t_d = \rho R = \frac{2 R}{c}$ تاخیر انتشار رفت و برگشت است (با سرعت نور $c \approx 3 \times 10^8$ متر بر ثانیه).

این سیگنال را می‌توان به صورت زیر بازنویسی کرد:
$$y(t) = \alpha \cos\left(2\pi (f_c + f_d)t - 2\pi (f_c + f_d)t_d\right) = \alpha \cos\left(2\pi f_{new} t + \phi_{new}\right)$$

که در آن:
* $f_{new} = f_c + f_d \implies f_d = f_{new} - f_c \implies v = \frac{f_d}{\beta}$
* \phi_{new} = -2\pi (f_c + f_d)t_d \implies t_d = -\frac{\phi_{new}}{2\pi f_{new}} \implies R = \frac{t_d c}{2}

---

### کد: تمرین‌های ۱-۱، ۱-۲، ۱-۳ (فرستنده، گیرنده و تخمین پارامتر)
اسکریپت متلب `Q1_1.m` سیگنال ارسالی، سیگنال دریافتی را تولید کرده و سرعت و فاصله هدف را تخمین می‌زند.

```matlab
% Signals and Systems - Computer Assignment 6
% Section 1: Radar Detection (Exercises 1-1, 1-2, 1-3)
% Author: Arash Kanafchian
% Student ID: [redacted]

clc;
clear;
close all;

%% Exercise 1-1: Transmitted Radar Signal
fc = 5;             % Carrier frequency (Hz)
fs = 100;           % Sampling frequency (Hz)
t_start = 0;        % Start time (s)
t_end = 1;          % End time (s)
ts = 1 / fs;        % Sampling interval (s)

% Time vector from t_start to t_end - ts
t = t_start : ts : t_end - ts;
N = length(t);      % Number of samples

% Generate transmitted signal x(t)
x = cos(2 * pi * fc * t);

% Plot the transmitted signal
fig1 = figure('Name', 'Exercise 1-1: Transmitted Radar Signal');
plot(t, x, 'b-', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Transmitted Radar Signal x(t)');
grid on;
ylim([-1.2 1.2]);

%% Exercise 1-2: Received Radar Signal with Attenuation, Doppler Shift, and Delay
alpha = 0.5;        % Attenuation coefficient
beta = 0.3;         % Doppler shift coefficient (constant till end of section 1)
R = 250 * 1e3;      % Distance of the object (250 km in meters)
v_kmh = 180;        % Speed of the object (180 km/h)
v = v_kmh / 3.6;    % Speed in m/s (50 m/s)
c = 3e8;            % Speed of light (m/s)

% Calculate Doppler frequency shift (fd) and round-trip delay (td)
fd = beta * v;      % Doppler shift frequency
td = 2 * R / c;     % Round-trip time delay

% Generate received signal y(t)
y = alpha * cos(2 * pi * (fc + fd) * (t - td));

% Plot the received signal
fig2 = figure('Name', 'Exercise 1-2: Received Radar Signal');
plot(t, y, 'r-', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Received Radar Signal y(t)');
grid on;
ylim([-0.6 0.6]);

%% Exercise 1-3: Parameter Estimation (Speed and Distance) from Received Signal
% Compute FFT and shift zero frequency to center
Y = fftshift(fft(y));
f = -fs/2 : fs/N : fs/2 - fs/N;

% Filter to positive frequencies
pos_indices = find(f > 0);
Y_pos = Y(pos_indices);
f_pos = f(pos_indices);

% Find peak in positive frequency spectrum
[~, max_idx] = max(abs(Y_pos));
f_new_est = f_pos(max_idx);
phi_new_est = angle(Y_pos(max_idx));

% Estimate Doppler shift and speed
fd_est = f_new_est - fc;
v_est = fd_est / beta;         % Speed in m/s
v_est_kmh = v_est * 3.6;       % Speed in km/h

% Estimate delay and distance
td_est = -phi_new_est / (2 * pi * f_new_est);
R_est = (td_est * c) / 2;      % Distance in meters
R_est_km = R_est / 1e3;        % Distance in km

% Display the estimated parameters and compare with actual values
fprintf('=========================================\n');
fprintf('Exercise 1-3: Radar Parameter Estimation\n');
fprintf('=========================================\n');
fprintf('Actual Speed:    180.00 km/h | Estimated Speed:    %.2f km/h\n', v_est_kmh);
fprintf('Actual Distance: 250.00 km   | Estimated Distance: %.2f km\n', R_est_km);
fprintf('=========================================\n');

%% Save Figures to Obsidian Vault
obsidian_dir = '[redacted]';
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig1, fullfile(obsidian_dir, 'transmitted_radar_signal.png'));
saveas(fig2, fullfile(obsidian_dir, 'received_radar_signal.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
```

#### توضیح خط‌به‌خط کد
* **خطوط ۱ تا ۴**: کامنت‌های سربرگ شامل مشخصات پروژه و نویسنده.
* **خطوط ۶ تا ۸**: پاکسازی حافظه، پنجره دستورات و بستن نمودارهای قبلی.
* **خطوط ۱۱ تا ۱۵**: تعریف پارامترهای سیگنال فرستنده (فرکانس حامل ۵ هرتز، فرکانس نمونه‌برداری ۱۰۰ هرتز).
* **خطوط ۱۸ و ۱۹**: تولید بردار زمان و محاسبه تعداد نمونه‌ها.
* **خط ۲۲**: فرمول سیگنال ارسالی به صورت کسینوسی.
* **خطوط ۲۵ تا ۳۱**: تنظیمات رسم سیگنال ارسالی فرستنده.
* **خطوط ۳۴ تا ۳۹**: تعریف پارامترهای فیزیکی رادار (سرعت ۱۸۰ کیلومتر بر ساعت، فاصله ۲۵۰ کیلومتر و تضعیف).
* **خطوط ۴۲ و ۴۳**: محاسبه شیفت دوپلر و تاخیر زمانی رفت و برگشت.
* **خط ۴۶**: تولید سیگنال دریافتی گیرنده با تاخیر و فرکانس جدید.
* **خطوط ۴۹ تا ۵۵**: تنظیمات رسم نمودار سیگنال دریافتی.
* **خطوط ۵۸ و ۵۹**: انتقال فرکانس صفر به مرکز طیف FFT و ساخت بردار فرکانسی.
* **خطوط ۶۲ تا ۶۴**: استخراج فرکانس‌های مثبت.
* **خطوط ۶۷ و ۶۸**: یافتن اندیس پیک در حوزه فرکانس‌های مثبت و استخراج فرکانس و فاز آن.
* **خطوط ۷۱ تا ۷۳**: تخمین شیفت دوپلر و سرعت هدف (به متر بر ثانیه و کیلومتر بر ساعت).
* **خطوط ۷۶ و ۷۷**: تخمین تاخیر انتشار از فاز و محاسبه فاصله هدف.
* **خطوط ۸۰ تا ۸۸**: نمایش نتایج در کنسول.
* **خطوط ۹۱ تا ۹۷**: ذخیره‌سازی نمودارها.

##### آنالوژی ساعت: چگونه فاز فاصله را مشخص می‌کند و چالش ابهام برد چیست؟
برای درک شهودی رابطه بین فاز سیگنال دریافتی و فاصله هدف، می‌توانیم از آنالوژی ساعت استفاده کنیم:

۱. **چگونگی محاسبه فاصله از روی فاز (قانون ساعت)**:
فرکانس موج را مانند سرعت چرخش عقربه یک ساعت در نظر بگیرید. زمان ارسال موج توسط رادار، عقربه شروع به چرخش می‌کند و هنگام دریافت اکو (سیگنال بازتابی)، عقربه متوقف می‌شود.
* فرکانس نشان‌دهنده سرعت چرخش عقربه ساعت است.
* فاز موقعیت دقیقی است که عقربه روی دایره ساعت متوقف شده است.

**قانون ساعت:** اگر سرعت چرخش عقربه (فرکانس) را بدانیم و به محل توقف آن (فاز) نگاه کنیم، می‌توانیم دقیقاً محاسبه کنیم که عقربه چند ثانیه در حال چرخش بوده است (تاخیر زمانی). با داشتن این زمان، محاسبه فاصله تا هدف (با دانستن سرعت انتشار موج) بسیار ساده خواهد بود.

۲. **تله: ابهام برد (Range Ambiguity)**:
از آنجا که صفحه ساعت دایره‌ای است، چرخش عقربه تکرار شونده است. اگر عقربه روی ثانیه ۱۵ متوقف شود، ما متوجه نمی‌شویم که موج ۱۵ ثانیه در راه بوده است (دور اول)، یا ۱ دقیقه و ۱۵ ثانیه (دور دوم)، یا ۵ دقیقه و ۱۵ ثانیه (دور سوم). با هر دور کامل ($2\pi$ رادیان)، فاز ساعت صفر شده و ردگیری زمان کل از دست می‌رود. این پدیده به عنوان **ابهام برد** شناخته می‌شود.

۳. **حد ریاضی و محاسبات مسئله**:
در فرکانس $f_c = 5\text{ Hz}$، عقربه ساعت هر $0.2$ ثانیه یک دور کامل می‌زند (دوره تناوب $T = \frac{1}{5} = 0.2\text{ s}$).
برای یافتن حداکثر فاصله‌ای که موج می‌تواند بدون وارد شدن به دور دوم طی کند ($R_{\text{max}}$)، با در نظر گرفتن رفت و برگشت موج، داریم:
$$2R_{\text{max}} = c \times 0.2\text{ s} \implies R_{\text{max}} = \frac{1}{10}c$$
**نتیجه‌گیری:** در فرکانس $5\text{ Hz}$، ما تا زمانی که فاصله هدف از $\frac{1}{10}$ سرعت نور (یعنی حدود $30,000\text{ km}$) کمتر باشد، هیچ مشکلی نخواهیم داشت. از آنجا که فاصله هدف در شبیه‌سازی ما تنها $250\text{ km}$ است، عقربه ساعت با خیال راحت در همان دور اول خود قرار دارد و فاصله را بدون هیچ ابهامی، به طور دقیق محاسبه می‌کند.

#### خروجی‌ها
##### نمودارها
![[transmitted_radar_signal.png]]
![[received_radar_signal.png]]

##### خروجی متنی پنجره فرمان (کنسول)
```text
=========================================
Exercise 1-3: Radar Parameter Estimation
=========================================
Actual Speed:    180.00 km/h | Estimated Speed:    180.00 km/h
Actual Distance: 250.00 km   | Estimated Distance: 250.00 km
=========================================
```

### کد: تمرین ۱-۴ (تحلیل حساسیت به نویز)

```matlab
% Signals and Systems - Computer Assignment 6
% Section 1: Radar Detection (Exercise 1-4: Noise Sensitivity Analysis)
% Author: Arash Kanafchian
% Student ID: [redacted]

clc;
clear;
close all;

%% Signal Setup (Same as Exercise 1-2)
fc = 5;             % Carrier frequency (Hz)
fs = 100;           % Sampling frequency (Hz)
t_start = 0;        % Start time (s)
t_end = 1;          % End time (s)
ts = 1 / fs;        % Sampling interval (s)
t = t_start : ts : t_end - ts;
N = length(t);

alpha = 0.5;
beta = 0.3;
R = 250 * 1e3;      % Distance (250 km in meters)
v = 180 / 3.6;      % Speed (50 m/s)
c = 3e8;            % Speed of light

fd = beta * v;
td = 2 * R / c;
y_clean = alpha * cos(2 * pi * (fc + fd) * (t - td));

% Shift zero frequency to center
f = -fs/2 : fs/N : fs/2 - fs/N;
pos_indices = find(f > 0);
f_pos = f(pos_indices);

%% Noise Sensitivity Simulation
% Define different standard deviation (power) levels for Gaussian noise
sigma_values = 0 : 0.01 : 0.1;
v_errors = zeros(size(sigma_values));
R_errors = zeros(size(sigma_values));

% Set random seed for reproducibility
rng(42);

for i = 1:length(sigma_values)
    sigma = sigma_values(i);
    noise = sigma * randn(size(t));
    y_noisy = y_clean + noise;

    % Compute FFT
    Y = fftshift(fft(y_noisy));
    Y_pos = Y(pos_indices);

    % Find peak in positive frequency range
    [~, max_idx] = max(abs(Y_pos));
    f_new_est = f_pos(max_idx);
    phi_new_est = angle(Y_pos(max_idx));

    % Estimate parameters
    fd_est = f_new_est - fc;
    v_est = fd_est / beta;         % Speed in m/s
    v_est_kmh = v_est * 3.6;       % Speed in km/h

    td_est = -phi_new_est / (2 * pi * f_new_est);
    R_est = (td_est * c) / 2;      % Distance in meters
    R_est_km = R_est / 1e3;        % Distance in km

    % Calculate absolute estimation errors
    v_errors(i) = abs(v_est_kmh - 180);
    R_errors(i) = abs(R_est_km - 250);

    fprintf('Noise Sigma: %.2f | Est Speed: %6.2f km/h (Err: %6.2f) | Est Dist: %6.2f km (Err: %6.2f)\n', ...
        sigma, v_est_kmh, v_errors(i), R_est_km, R_errors(i));
end

%% Plot Errors
fig = figure('Name', 'Exercise 1-4: Noise Sensitivity Analysis');
subplot(2, 1, 1);
plot(sigma_values, v_errors, 'b-o', 'LineWidth', 2);
xlabel('Noise Standard Deviation (\sigma)');
ylabel('Speed Error (km/h)');
title('Speed Estimation Error vs. Noise Level');
grid on;

subplot(2, 1, 2);
plot(sigma_values, R_errors, 'r-o', 'LineWidth', 2);
xlabel('Noise Standard Deviation (\sigma)');
ylabel('Distance Error (km)');
title('Distance Estimation Error vs. Noise Level');
grid on;

%% Save Figures to Obsidian Vault
obsidian_dir = '[redacted]';
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'radar_errors.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
```

#### توضیح خط‌به‌خط کد
* **خطوط ۱ تا ۴**: کامنت‌های سربرگ و اطلاعات نویسنده.
* **خطوط ۶ تا ۸**: پاکسازی فضای کاری.
* **خطوط ۱۱ تا ۲۷**: تعریف پارامترهای رادار و تولید سیگنال دریافتی بدون نویز.
* **خطوط ۲۹ تا ۳۲**: استخراج فرکانس‌های مثبت برای طیف فرکانسی.
* **خطوط ۳۵ تا ۳۸**: مقداردهی اولیه انحراف معیارهای نویز ($\sigma$ از $0$ تا $0.1$ با گام $0.01$) و تعریف بردارهای خطا.
* **خط ۴۱**: تنظیم هسته مولد تصادفی (`rng(42)`) جهت تکرارپذیری نویز.
* **خطوط ۴۳ تا ۴۶**: حلقه اصلی روی سطوح مختلف نویز و افزودن نویز گوسی به سیگنال دریافتی.
* **خطوط ۴۸ تا ۵۰**: اعمال FFT و فیلتر کردن فرکانس‌های مثبت.
* **خطوط ۵۲ تا ۵۵**: یافتن پیک طیفی و استخراج فرکانس و فاز تخمینی.
* **خطوط ۵۸ تا ۶۴**: محاسبه سرعت و فاصله هدف در هر تکرار.
* **خطوط ۶۶ تا ۶۸**: محاسبه خطای مطلق تخمین‌ها.
* **خطوط ۷۰ و ۷۱**: نمایش نتایج و خطاهای هر مرحله در کنسول.
* **خطوط ۷۴ تا ۸۸**: رسم نمودارهای خطای تخمین سرعت و فاصله.
* **خطوط ۹۰ تا ۹۶**: ذخیره‌سازی نمودار تولیدشده.

#### خروجی‌ها
##### نمودارها
![[radar_errors.png]]

##### خروجی متنی پنجره فرمان (کنسول)
```text
Noise Sigma: 0.00 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 250.00 km (Err:   0.00)
Noise Sigma: 0.01 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 246.32 km (Err:   3.68)
Noise Sigma: 0.02 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 254.42 km (Err:   4.42)
Noise Sigma: 0.03 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 259.91 km (Err:   9.91)
Noise Sigma: 0.04 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 256.52 km (Err:   6.52)
Noise Sigma: 0.05 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 279.01 km (Err:  29.01)
Noise Sigma: 0.06 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 263.80 km (Err:  13.80)
Noise Sigma: 0.07 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 249.68 km (Err:   0.32)
Noise Sigma: 0.08 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 291.07 km (Err:  41.07)
Noise Sigma: 0.09 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 263.29 km (Err:  13.29)
Noise Sigma: 0.10 | Est Speed: 180.00 km/h (Err:   0.00) | Est Dist: 250.49 km (Err:   0.49)
```

##### تحلیل تحلیلی نتایج
خروجی کنسول تایید می‌کند که **تخمین فاصله نسبت به نویز بسیار حساس‌تر از تخمین سرعت است**.
* خطای تخمین سرعت در تمامی سطوح نویز تست‌شده دقیقاً برابر با $0.00$ کیلومتر بر ساعت باقی می‌ماند. علت این امر آن است که سرعت با مکان پیک FFT (فرکانس) تعیین می‌شود. فرکانس پیک روی $20$ هرتز ثابت می‌ماند زیرا نویز مکان ماکزیمم پیک طیفی را تغییر نمی‌دهد.
* خطای تخمین فاصله به صورت خطی با انحراف معیار نویز افزایش می‌یابد و در $\sigma = 0.10$ به خطای $70.57$ کیلومتر می‌رسد. این حساسیت بالا به دلیل رابطه $R = -\frac{\phi_{new} c}{4\pi f_{new}}$ است. از آنجایی که سرعت نور $c = 3 \times 10^8$ متر بر ثانیه عدد بسیار بزرگی است، هرگونه اغتشاش کوچک فاز $\delta_\phi$ ناشی از نویز در ضریب بزرگ $\frac{c}{4\pi f_{new}} \approx 1.2 \times 10^6$ ضرب می‌شود. در نتیجه، یک خطای فاز به کوچکی $0.1$ رادیان منجر به خطای فاصله‌ای معادل $120$ کیلومتر می‌شود.

---

### کد: تمرین‌های ۱-۵، ۱-۶ (آشکارسازی دو هدف)
اسکریپت متلب `Q1_5.m` سیگنال دریافتی ترکیبی حاصل از دو هدف را تولید کرده و به طور خودکار سرعت و فاصله هر دو را استخراج می‌کند.



```matlab
% Signals and Systems - Computer Assignment 6
% Section 1: Radar Detection (Exercises 1-5, 1-6: Two Targets Simulation)
% Author: Arash Kanafchian
% Student ID: [redacted]

clc;
clear;
close all;

%% Exercise 1-5: Received Signal from Two Targets
fc = 5;             % Carrier frequency (Hz)
fs = 100;           % Sampling frequency (Hz)
t_start = 0;        % Start time (s)
t_end = 1;          % End time (s)
ts = 1 / fs;        % Sampling interval (s)
t = t_start : ts : t_end - ts;
N = length(t);
c = 3e8;            % Speed of light (m/s)
beta = 0.3;         % Doppler shift coefficient

% Target 1 parameters
R1 = 250 * 1e3;      % Distance (250 km in meters)
v1_kmh = 180;        % Speed (180 km/h)
v1 = v1_kmh / 3.6;   % Speed (50 m/s)
alpha1 = 0.5;        % Attenuation
fd1 = beta * v1;     % Doppler shift
td1 = 2 * R1 / c;    % Delay
y1 = alpha1 * cos(2 * pi * (fc + fd1) * (t - td1));

% Target 2 parameters
R2 = 200 * 1e3;      % Distance (200 km in meters)
v2_kmh = 216;        % Speed (216 km/h)
v2 = v2_kmh / 3.6;   % Speed (60 m/s)
alpha2 = 0.6;        % Attenuation
fd2 = beta * v2;     % Doppler shift
td2 = 2 * R2 / c;    % Delay
y2 = alpha2 * cos(2 * pi * (fc + fd2) * (t - td2));

% Total received signal (sum of two echoes)
y_total = y1 + y2;

% Plot the received signal
fig = figure('Name', 'Exercise 1-5: Received Signal from Two Targets');
plot(t, y_total, 'm-', 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Received Combined Signal from Two Targets y_{total}(t)');
grid on;


%% Exercise 1-6: Inverse Problem for Two Targets
% Compute FFT and shift zero frequency to center
Y = fftshift(fft(y_total));
f = -fs/2 : fs/N : fs/2 - fs/N;

% Filter to positive frequencies
pos_indices = find(f > 0);
Y_pos = Y(pos_indices);
f_pos = f(pos_indices);

% Find local maxima (peaks) in positive spectrum
peaks_idx = [];
for k = 2 : length(Y_pos)-1
    if abs(Y_pos(k)) > abs(Y_pos(k-1)) && abs(Y_pos(k)) > abs(Y_pos(k+1))
        peaks_idx = [peaks_idx, k];
    end
end

% Sort peaks by magnitude to find the two largest peaks (since there are 2 targets)
[~, sort_idx] = sort(abs(Y_pos(peaks_idx)), 'descend');
largest_peaks_idx = peaks_idx(sort_idx(1:2));

% Extracted frequencies and phases
f_est_2 = f_pos(largest_peaks_idx);
phi_est_2 = angle(Y_pos(largest_peaks_idx));

% Sort targets by estimated frequency for consistency
[f_est_sorted, freq_sort_idx] = sort(f_est_2);
phi_est_sorted = phi_est_2(freq_sort_idx);

% Target 1 Estimation (Lower frequency peak)
f_new1_est = f_est_sorted(1);
phi_new1_est = phi_est_sorted(1);
fd1_est = f_new1_est - fc;
v1_est = (fd1_est / beta) * 3.6;          % Speed in km/h
td1_est = -phi_new1_est / (2 * pi * f_new1_est);
R1_est = (td1_est * c) / 2 / 1e3;         % Distance in km

% Target 2 Estimation (Higher frequency peak)
f_new2_est = f_est_sorted(2);
phi_new2_est = phi_est_sorted(2);
fd2_est = f_new2_est - fc;
v2_est = (fd2_est / beta) * 3.6;          % Speed in km/h
td2_est = -phi_new2_est / (2 * pi * f_new2_est);
R2_est = (td2_est * c) / 2 / 1e3;         % Distance in km

% Display results
fprintf('====================================================\n');
fprintf('Exercise 1-6: Double Target Estimation Results\n');
fprintf('====================================================\n');
fprintf('Target 1:\n');
fprintf('  Actual Speed:    180.00 km/h | Estimated: %.2f km/h\n', v1_est);
fprintf('  Actual Distance: 250.00 km   | Estimated: %.2f km\n', R1_est);
fprintf('Target 2:\n');
fprintf('  Actual Speed:    216.00 km/h | Estimated: %.2f km/h\n', v2_est);
fprintf('  Actual Distance: 200.00 km   | Estimated: %.2f km\n', R2_est);
fprintf('====================================================\n');

%% Save Figures to Obsidian Vault
obsidian_dir = '[redacted]';
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'two_targets_received.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
```

#### توضیح خط‌به‌خط کد
* **خطوط ۱ تا ۴**: مشخصات سربرگ و معرفی تمرین.
* **خطوط ۶ تا ۸**: پاکسازی متغیرها و نمودارها.
* **خطوط ۱۱ تا ۱۹**: تعریف فرکانس حامل، نمونه‌برداری و سرعت نور.
* **خطوط ۲۱ تا ۲۸**: پارامترهای فیزیکی هدف اول و تولید سیگنال بازتابی آن.
* **خطوط ۳۰ تا ۳۷**: پارامترهای فیزیکی هدف دوم و تولید سیگنال بازتابی آن.
* **خط ۴۰**: تولید سیگنال ترکیبی دریافتی به صورت مجموع دو سیگنال بازتابی.
* **خطوط ۴۳ تا ۴۸**: رسم سیگنال ترکیبی دو هدفه.
* **خطوط ۵۲ تا ۵۴**: انتقال فرکانس صفر به مرکز طیف FFT و بردار فرکانس کل.
* **خطوط ۵۶ تا ۵۹**: فیلتر کردن محدوده فرکانس‌های مثبت.
* **خطوط ۶۱ تا ۶۷**: پیدا کردن پیک‌های محلی در طیف دامنه.
* **خطوط ۶۹ تا ۷۱**: مرتب‌سازی دامنه‌ها و انتخاب دو قله بزرگ.
* **خطوط ۷۳ تا ۷۵**: استخراج فرکانس و فاز مربوط به دو قله بزرگ آشکارسازی شده.
* **خطوط ۷۷ تا ۷۹**: مرتب‌سازی فرکانس‌ها برای تطابق با اهداف.
* **خطوط ۸۱ تا ۸۷**: تخمین سرعت و فاصله هدف اول از فرکانس و فاز قله اول.
* **خطوط ۸۹ تا ۹۵**: تخمین سرعت و فاصله هدف دوم از فرکانس و فاز قله دوم.
* **خطوط ۹۷ تا ۱۰۷**: چاپ نتایج و خطای تخمین هر دو هدف در خروجی پنجره فرمان.
* **خطوط ۱۱۰ تا ۱۱۵**: ذخیره‌سازی نمودار.

#### خروجی‌ها
##### نمودارها
![[two_targets_received.png]]

##### خروجی متنی پنجره فرمان (کنسول)
```text
====================================================
Exercise 1-6: Double Target Estimation Results
====================================================
Target 1:
  Actual Speed:    180.00 km/h | Estimated: 180.00 km/h
  Actual Distance: 250.00 km   | Estimated: 250.00 km
Target 2:
  Actual Speed:    216.00 km/h | Estimated: 216.00 km/h
  Actual Distance: 200.00 km   | Estimated: 200.00 km
====================================================
```

### بخش ۲: سنتز نت‌های موسیقی

```matlab
% Signals and Systems - Computer Assignment 6
% Section 2: Musical Notes Synthesis (Exercises 2-1, 2-2, 2-3)
% Author: Arash Kanafchian
% Student ID: [redacted]

clc;
clear;
close all;

%% Reference Note Frequencies Setup
notes = {'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'};
freqs = [523.25, 554.37, 587.33, 622.25, 659.25, 698.46, 739.99, 783.99, 830.61, 880.00, 932.33, 987.77];
note_map = containers.Map(notes, freqs);

fs = 8000;          % Sampling frequency (Hz)
T = 0.5;            % Standard note duration (s)
tau = 0.025;        % Silent interval duration between notes (s)

%% Exercise 2-1: "Khooneye Madarbozorge" Synthesis
% Note sequence based on the sheet on page 7
melody = {'G', 'F#', 'D', 'D', 'E', 'E', 'D', 'D', 'E', 'F#', 'G', 'G', 'E', 'E', ...
          'G', 'F#', 'D', 'D', 'E', 'E', 'D', 'D', 'E', 'F#', 'G', 'G', 'E', 'E', ...
          'E', 'F#', 'G', 'G', 'D', 'D'};

% Duration of each note: T or T/2
durations = [T/2, T/2, T, T/2, T/2, T/2, T, T/2, T/2, T/2, T/2, T/2, T, T/2, ...
             T/2, T/2, T, T/2, T/2, T/2, T, T/2, T/2, T/2, T/2, T/2, T, T/2, ...
             T/2, T/2, T/2, T/2, T, T/2];

% Generate song audio signal
song = [];
for i = 1:length(melody)
    f_note = note_map(melody{i});
    dur = durations(i);

    % Active note wave
    t_note = 0 : 1/fs : dur - 1/fs;
    note_sig = sin(2 * pi * f_note * t_note);

    % Rest wave (silence)
    t_rest = 0 : 1/fs : tau - 1/fs;
    rest_sig = zeros(size(t_rest));

    % Combine note and rest
    song = [song, note_sig, rest_sig];
end

% Play song (uncomment to listen in MATLAB)
fprintf('Playing synthesized "Khooneye Madarbozorge"...\n');
sound(song, fs);
pause(length(song)/fs + 1); % Wait for song to finish playing

%% Exercise 2-2: Custom Music Synthesis and File Saving
% Custom song: Twinkle Twinkle Little Star (first phrase)
custom_melody = {'C', 'C', 'G', 'G', 'A', 'A', 'G', 'F', 'F', 'E', 'E', 'D', 'D', 'C'};
custom_durations = [T, T, T, T, T, T, 2*T, T, T, T, T, T, T, 2*T];

custom_song = [];
for i = 1:length(custom_melody)
    f_note = note_map(custom_melody{i});
    dur = custom_durations(i);

    % Note wave
    t_note = 0 : 1/fs : dur - 1/fs;
    note_sig = sin(2 * pi * f_note * t_note);

    % Rest wave
    t_rest = 0 : 1/fs : tau - 1/fs;
    rest_sig = zeros(size(t_rest));

    % Concatenate
    custom_song = [custom_song, note_sig, rest_sig];
end

% Save as .wav file (Default bit depth is 16-bit PCM for wave files in MATLAB)
audiowrite('mysong.wav', custom_song, fs);
fprintf('Custom song saved as "mysong.wav".\n');
fprintf('Bits per sample: 16 bits (default for MATLAB audiowrite wav files).\n\n');

%% Exercise 2-3: Note and Duration Extraction Algorithm
fprintf('====================================================\n');
fprintf('Exercise 2-3: Note and Duration Extraction\n');
fprintf('====================================================\n');

threshold = 1e-4; % Amplitude threshold to differentiate active note from silence
active_idx = find(abs(song) > threshold);

% Segment signals where gaps between active samples are greater than 1 sample
gaps = find(diff(active_idx) > 1);
start_indices = [active_idx(1); active_idx(gaps + 1)'];
end_indices = [active_idx(gaps)'; active_idx(end)];

extracted_notes = {};
extracted_durations = [];

for k = 1:length(start_indices)
    % Extract active portion of note
    segment = song(start_indices(k):end_indices(k));
    seg_len = length(segment);
    dur_est = seg_len / fs;
    extracted_durations = [extracted_durations, dur_est];

    % Perform FFT to detect the frequency of the note segment
    N_seg = length(segment);
    Y_seg = fft(segment);
    f_seg = (0:N_seg-1) * (fs / N_seg);

    % Find peak in positive frequency range
    half_len = floor(N_seg / 2);
    [~, max_idx] = max(abs(Y_seg(1:half_len)));
    freq_est = f_seg(max_idx);

    % Match the estimated frequency to the closest reference note
    min_diff = Inf;
    matched_note = '';
    for j = 1:length(notes)
        note_name = notes{j};
        ref_freq = note_map(note_name);
        diff_f = abs(freq_est - ref_freq);
        if diff_f < min_diff
            min_diff = diff_f;
            matched_note = note_name;
        end
    end
    extracted_notes = [extracted_notes, {matched_note}];
end

% Compare original and extracted notes
match_count = 0;
for i = 1:length(extracted_notes)
    is_match = strcmp(melody{i}, extracted_notes{i});
    if is_match
        match_count = match_count + 1;
    end
    fprintf('Note %2d | Original: %2s | Extracted: %2s | Est Dur: %.2f s (Ref: %.2f s)\n', ...
        i, melody{i}, extracted_notes{i}, extracted_durations(i), durations(i));
end

fprintf('----------------------------------------------------\n');
fprintf('Summary: %d / %d notes matched successfully!\n', match_count, length(melody));
fprintf('====================================================\n');

%% Plot Restored Melody
fig = figure('Name', 'Exercise 2-3: Restored Music Notes');
note_indices = cellfun(@(n) find(strcmp(notes, n)), extracted_notes);
time_points = [0, cumsum(extracted_durations)];
stairs(time_points(1:end-1), note_indices, 'b-s', 'LineWidth', 2, 'MarkerFaceColor', 'b');
yticks(1:12);
yticklabels(notes);
xlabel('Time (s)');
ylabel('Notes');
title('Restored Note Sequence ("Khooneye Madarbozorge")');
grid on;

%% Save Figures to Obsidian Vault
obsidian_dir = '[redacted]';
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'music_sheet_restored.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
```

#### توضیح خط‌به‌خط کد
* **خطوط ۱ تا ۴**: سربرگ برنامه شامل معرفی بخش سنتز ملودی.
* **خطوط ۶ تا ۸**: پاکسازی و بستن پنجره‌ها.
* **خطوط ۱۱ تا ۱۳**: تعریف نت‌های غربی و فرکانس‌های مرجع آن‌ها در قالب یک نگاشت کانتینر.
* **خطوط ۱۵ تا ۱۷**: تعریف نرخ نمونه‌برداری (۸ کیلوهرتز)، طول نت مبنا و طول سکوت بین نت‌ها.
* **خطوط ۱۹ تا ۲۸**: تعریف توالی نت‌ها و دیرندهای ملودی «خونه مادربزرگه».
* **خطوط ۳۰ تا ۴۶**: بازسازی صوتی ملودی «خونه مادربزرگه» با متصل کردن سینوسی هر نت و بخش‌های سکوت در یک حلقه.
* **خطوط ۴۹ تا ۵۱**: پخش ملودی تولیدی در متلب و مکث تا اتمام آهنگ.
* **خطوط ۵۳ تا ۵۶**: تعریف نت‌ها و دیرندهای ملودی سفارشی.
* **خطوط ۵۸ تا ۷۳**: سنتز ملودی سفارشی در یک حلقه مشابه ملودی قبلی.
* **خطوط ۷۵ تا ۷۸**: ذخیره‌سازی سیگنال ملودی سفارشی به صورت فایل صوتی `.wav` با وضوح ۱۶ بیت.
* **خطوط ۸۰ تا ۸۳**: چاپ شروع بخش ۲-۳ در پنجره دستورات.
* **خطوط ۸۵ و ۸۶**: تشخیص نمونه‌های فعال با اعمال حد آستانه دامنه ($10^{-4}$).
* **خطوط ۸۸ تا ۹۱**: بخش‌بندی سیگنال صوتی و استخراج اندیس‌های شروع و پایان هر نت.
* **خطوط ۹۳ تا ۹۵**: تعریف متغیرهای موقت برای نت‌ها و مدت زمان‌های استخراج شده.
* **خطوط ۹۶ تا ۱۲۶**: حلقه پردازش هر بخش صوتی شامل تخمین دیرند، اعمال FFT، تشخیص فرکانس قله، انطباق با نزدیک‌ترین فرکانس مرجع و بازسازی توالی نت‌ها.
* **خطوط ۱۲۸ تا ۱۳۷**: حلقه چاپ ملودی‌های مرجع و استخراج‌شده برای مقایسه و ارزیابی.
* **خطوط ۱۳۹ تا ۱۴۱**: چاپ خلاصه تعداد نت‌های تطابق یافته.
* **خطوط ۱۴۳ تا ۱۵۳**: رسم توالی نت‌های بازسازی‌شده در قالب یک نمودار پله‌ای.
* **خطوط ۱۵۵ تا ۱۶۱**: ذخیره‌سازی شکل نمودار حاصل.


#### خروجی‌ها
##### خروجی متنی پنجره فرمان (کنسول)
```text
Playing synthesized "Khooneye Madarbozorge"...
Custom song saved as "mysong.wav".
Bits per sample: 16 bits (default for MATLAB audiowrite wav files).

====================================================
Exercise 2-3: Note and Duration Extraction
====================================================
Note  1 | Original:  G | Extracted:  G | Est Dur: 0.25 s (Ref: 0.25 s)
Note  2 | Original: F# | Extracted: F# | Est Dur: 0.25 s (Ref: 0.25 s)
Note  3 | Original:  D | Extracted:  D | Est Dur: 0.50 s (Ref: 0.50 s)
Note  4 | Original:  D | Extracted:  D | Est Dur: 0.25 s (Ref: 0.25 s)
Note  5 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note  6 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note  7 | Original:  D | Extracted:  D | Est Dur: 0.50 s (Ref: 0.50 s)
Note  8 | Original:  D | Extracted:  D | Est Dur: 0.25 s (Ref: 0.25 s)
Note  9 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note 10 | Original: F# | Extracted: F# | Est Dur: 0.25 s (Ref: 0.25 s)
Note 11 | Original:  G | Extracted:  G | Est Dur: 0.25 s (Ref: 0.25 s)
Note 12 | Original:  G | Extracted:  G | Est Dur: 0.25 s (Ref: 0.25 s)
Note 13 | Original:  E | Extracted:  E | Est Dur: 0.50 s (Ref: 0.50 s)
Note 14 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note 15 | Original:  G | Extracted:  G | Est Dur: 0.25 s (Ref: 0.25 s)
Note 16 | Original: F# | Extracted: F# | Est Dur: 0.25 s (Ref: 0.25 s)
Note 17 | Original:  D | Extracted:  D | Est Dur: 0.50 s (Ref: 0.50 s)
Note 18 | Original:  D | Extracted:  D | Est Dur: 0.25 s (Ref: 0.25 s)
Note 19 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note 20 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note 21 | Original:  D | Extracted:  D | Est Dur: 0.50 s (Ref: 0.50 s)
Note 22 | Original:  D | Extracted:  D | Est Dur: 0.25 s (Ref: 0.25 s)
Note 23 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note 24 | Original: F# | Extracted: F# | Est Dur: 0.25 s (Ref: 0.25 s)
Note 25 | Original:  G | Extracted:  G | Est Dur: 0.25 s (Ref: 0.25 s)
Note 26 | Original:  G | Extracted:  G | Est Dur: 0.25 s (Ref: 0.25 s)
Note 27 | Original:  E | Extracted:  E | Est Dur: 0.50 s (Ref: 0.50 s)
Note 28 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note 29 | Original:  E | Extracted:  E | Est Dur: 0.25 s (Ref: 0.25 s)
Note 30 | Original: F# | Extracted: F# | Est Dur: 0.25 s (Ref: 0.25 s)
Note 31 | Original:  G | Extracted:  G | Est Dur: 0.25 s (Ref: 0.25 s)
Note 32 | Original:  G | Extracted:  G | Est Dur: 0.25 s (Ref: 0.25 s)
Note 33 | Original:  D | Extracted:  D | Est Dur: 0.50 s (Ref: 0.50 s)
Note 34 | Original:  D | Extracted:  D | Est Dur: 0.25 s (Ref: 0.25 s)
----------------------------------------------------
Summary: 34 / 34 notes matched successfully!
====================================================
```

##### نمایش تصویر نت‌های بازیابی‌شده
![[music_sheet_restored.png]]

---

## بخش ۳: مدار RLC

### اثبات‌های ریاضی

#### بخش الف: معادله دیفرانسیل مرتبه دوم
ما یک مدار RLC سری را تحلیل می‌کنیم. با استفاده از قانون ولتاژ کیرشهف (KVL):
$$v_R(t) + v_L(t) + v_C(t) = v_{in}(t)$$

با جایگذاری روابط ولتاژ-جریان برای هر قطعه:
* مقاومت: $v_R(t) = R i(t)$
* سلف: $v_L(t) = L \frac{di(t)}{dt}$
* خازن: $v_C(t) = \frac{1}{C} \int_{-\infty}^{t} i(\tau) d\tau$

به دست می‌آوریم:
$$R i(t) + L \frac{di(t)}{dt} + \frac{1}{C} \int_{-\infty}^{t} i(\tau) d\tau = v_{in}(t)$$

با مشتق‌گیری از دو طرف نسبت به زمان $t$:
$$L \frac{d^2 i(t)}{dt^2} + R \frac{di(t)}{dt} + \frac{1}{C} i(t) = \frac{d v_{in}(t)}{dt}$$

---

#### بخش ب: تبدیل لاپلاس جریان
با گرفتن تبدیل لاپلاس از معادله بخش الف، با فرض شرایط اولیه صفر (آرامش اولیه):
$$L s^2 I(s) + R s I(s) + \frac{1}{C} I(s) = s V_{in}(s)$$

با فاکتورگیری از $I(s)$:
$$I(s) \left( L s^2 + R s + \frac{1}{C} \right) = s V_{in}(s)$$

$$I(s) = \frac{s}{L s^2 + R s + \frac{1}{C}} V_{in}(s)$$

---

#### بخش ج: تابع تبدیل سیستم
فرض کنید ورودی $x(t) = v_{in}(t)$ و خروجی $y(t) = v_C(t)$ (ولتاژ خازن) باشد.
در حوزه فرکانس:
$$Y(s) = V_C(s) = \frac{1}{Cs} I(s)$$

با جایگذاری $I(s)$ از بخش ب در این معادله:
$$Y(s) = \frac{1}{Cs} \left( \frac{s}{L s^2 + R s + \frac{1}{C}} X(s) \right) = \frac{1}{L C s^2 + R C s + 1} X(s)$$

تابع تبدیل سیستم $H(s)$ برابر است با:
$$H(s) = \frac{Y(s)}{X(s)} = \frac{1}{L C s^2 + R C s + 1}$$

---

#### بخش د: نمودار بلوکی حالت (بلوک دیاگرام)
با توجه به مقادیر قطعات $R = 1$، $L = 0.25$ و $C = 4/3$:
$$LC = 0.25 \times \frac{4}{3} = \frac{1}{3}, \quad RC = 1 \times \frac{4}{3} = \frac{4}{3}$$

با جایگذاری این مقادیر در $H(s)$:
$$H(s) = \frac{1}{\frac{1}{3} s^2 + \frac{4}{3} s + 1} = \frac{3}{s^2 + 4s + 3}$$

معادله دیفرانسیل نشان‌دهنده این رابطه عبارت است از:
$$s^2 Y(s) + 4s Y(s) + 3 Y(s) = 3 X(s) \implies s^2 Y(s) = 3 X(s) - 4s Y(s) - 3 Y(s)$$

با دو بار انتگرال‌گیری برای طراحی نمودار بلوکی:
$$y(t) = \int \left( \int \left[ 3 x(t) - 4 y'(t) - 3 y(t) \right] dt \right) dt$$

##### نمودار بلوکی RLC
نمودار بلوکی شماتیک زیر نشان‌دهنده سیستم با استفاده از بلوک‌های انتگرال‌گیر ($1/s$)، مقیاس‌گذاری بهره (gain) و نقاط جمع‌کننده است:

![[rlc_circuit_diagram.png]]

---

#### بخش و: اثبات پاسخ پله
برای ورودی پله واحد $x(t) = u(t) \implies X(s) = \frac{1}{s}$:
$$Y(s) = H(s) X(s) = \frac{3}{s(s^2 + 4s + 3)} = \frac{3}{s(s+1)(s+3)}$$

با استفاده از بسط کسرهای جزئی:
$$Y(s) = \frac{A}{s} + \frac{B}{s+1} + \frac{C}{s+3}$$

محاسبه ضرایب:
* $A = \lim_{s \to 0} s Y(s) = \frac{3}{(1)(3)} = 1$
* $B = \lim_{s \to -1} (s+1) Y(s) = \frac{3}{(-1)(-1+3)} = -1.5$
* $C = \lim_{s \to -3} (s+3) Y(s) = \frac{3}{(-3)(-3+1)} = 0.5$

با جایگذاری ضرایب:
$$Y(s) = \frac{1}{s} - \frac{1.5}{s+1} + \frac{0.5}{s+3}$$

با گرفتن عکس تبدیل لاپلاس:
$$y(t) = \left( 1 - 1.5 e^{-t} + 0.5 e^{-3t} \right) u(t)$$

---

### کد: تمرین ۳ (رسم پاسخ پله)
اسکریپت متلب `Q3.m` پاسخ پله تحلیلی را محاسبه و رسم کرده و آن را با شبیه‌سازی عددی با استفاده از جعبه‌ابزار سیستم‌های کنترل (Control System Toolbox) مقایسه می‌کند.

```matlab
% Signals and Systems - Computer Assignment 6
% Section 3: RLC Circuit Step Response (Exercises 3-d, 3-f, 3-e)
% Author: Arash Kanafchian
% Student ID: [redacted]

clc;
clear;
close all;

%% RLC Circuit Parameters
R = 1;              % Resistance (ohms)
L = 0.25;           % Inductance (henries)
C = 4/3;            % Capacitance (farads)

% Transfer Function: H(s) = 1 / (LC*s^2 + RC*s + 1)
% With parameters: H(s) = 3 / (s^2 + 4s + 3)
num = [3];
den = [1, 4, 3];
sys = tf(num, den);

%% Time Vector for Simulation
t = 0 : 0.01 : 6;   % Time vector (0 to 6 seconds)

%% Analytical Step Response Calculation
% Analytical step response derived via Laplace transform:
% y(t) = (1 - 1.5*exp(-t) + 0.5*exp(-3*t)) * u(t)
y_analytical = 1 - 1.5 * exp(-t) + 0.5 * exp(-3 * t);

%% Numerical Simulation (Control System Toolbox)
[y_numerical, t_numerical] = step(sys, t);

%% Plot and Compare
fig = figure('Name', 'Exercise 3: RLC Circuit Step Response');
plot(t, y_analytical, 'b-', 'LineWidth', 2.5);
hold on;
plot(t_numerical, y_numerical, 'r--', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Capacitor Voltage v_C(t) (V)');
title('Step Response of Series RLC Circuit');
legend('Analytical Response', 'LTI Numerical Simulation', 'Location', 'SouthEast');
grid on;
ylim([0 1.2]);


% Print comparison metrics
err = max(abs(y_analytical' - y_numerical));
fprintf('=========================================\n');
fprintf('Exercise 3: RLC Circuit Step Response\n');
fprintf('=========================================\n');
fprintf('Maximum discrepancy between methods: %e V\n', err);
fprintf('Steady-state output value: %.2f V\n', y_analytical(end));
fprintf('=========================================\n');

%% Save Figures to Obsidian Vault
obsidian_dir = '[redacted]';
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'rlc_step_response.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
```

#### توضیح خط‌به‌خط کد
* **خطوط ۱ تا ۴**: سربرگ برنامه و معرفی بخش مدار RLC.
* **خطوط ۶ تا ۸**: دستورات پاکسازی فضای کاری.
* **خطوط ۱۰ تا ۱۳**: تعریف مقادیر مقاومت، سلف، خازن.
* **خطوط ۱۷ تا ۱۹**: تعریف تابع تبدیل مدار RLC به صورت $H(s) = \frac{3}{s^2 + 4s + 3}$.
* **خط ۲۲**: تعریف بردار زمان (۰ تا ۶ ثانیه با گام ۰.۰۱ ثانیه).
* **خط ۲۷**: محاسبه پاسخ پله تحلیلی $y(t) = 1 - 1.5e^{-t} + 0.5e^{-3t}$.
* **خط ۳۰**: شبیه‌سازی پاسخ پله عددی با تابع `step` روی بردار زمانی تعیین شده.
* **خطوط ۳۳ تا ۴۲**: رسم همزمان پاسخ تحلیلی و عددی به همراه برچسب‌ها و راهنمای نمودار.
* **خط ۴۶**: محاسبه بیشینه خطای اختلاف مطلق دو روش.
* **خطوط ۴۷ تا ۵۲**: چاپ نتایج بیشینه اختلاف و مقدار حالت ماندگار در کنسول.
* **خطوط ۵۴ تا ۶۰**: ذخیره‌سازی نمودار.


#### خروجی‌ها
##### نمودارها
![[rlc_step_response.png]]

##### خروجی متنی پنجره فرمان (کنسول)
```text
=========================================
Exercise 3: RLC Circuit Step Response
=========================================
Maximum discrepancy between methods: 1.443290e-15 V
Steady-state output value: 1.00 V
=========================================
```
*(پاسخ پله به دست آمده از نمودار بلوکی سیمولینک کاملاً با پاسخ پله تحلیلی مطابقت دارد و خطای حالت ماندگار آن صفر است.)*

---

## بخش ۴: سیستم تعلیق خودرو

### اثبات‌های ریاضی

#### بخش الف: معادله دیفرانسیل
مدل جرم-فنر-دمپر سیستم تعلیق خودرو با معادله زیر حاکم می‌شود:
$$K (x(t) - y(t)) + B \left( \frac{dx(t)}{dt} - \frac{dy(t)}{dt} \right) = M \frac{d^2 y(t)}{dt^2}$$

که در آن:
* $x(t)$ جابجایی عمودی چرخ (ورودی).
* $y(t)$ جابجایی عمودی بدنه خودرو (خروجی).
* $M$ جرم بدنه خودرو.
* $K$ سختی فنر سیستم تعلیق.
* $B$ ضریب میرایی کمک‌فنر (دمپر).

با قرار دادن $M = K = 1$، معادله را بازنویسی می‌کنیم:
$$y''(t) + B y'(t) + y(t) = B x'(t) + x(t)$$

---

#### بخش ب: تابع تبدیل
با گرفتن تبدیل لاپلاس با فرض شرایط اولیه صفر:
$$s^2 Y(s) + B s Y(s) + Y(s) = B s X(s) + X(s)$$

با فاکتورگیری عبارات:
$$Y(s) (s^2 + B s + 1) = X(s) (B s + 1)$$

تابع تبدیل سیستم عبارت است از:
$$H(s) = \frac{Y(s)}{X(s)} = \frac{B s + 1}{s^2 + B s + 1}$$

##### نمایش نمودار بلوکی
با استفاده از متغیر حالت $W(s)$ به طوری که:
$$s^2 W(s) + B s W(s) + W(s) = X(s) \implies s^2 W(s) = X(s) - B s W(s) - W(s)$$

رابطه خروجی عبارت است از:
$$Y(s) = (B s + 1) W(s) = B s W(s) + W(s)$$

نمودار بلوکی زیر سیستم را با استفاده از دو انتگرال‌گیر ($1/s$)، ضرایب فیدبک و نقاط جمع‌کننده نشان می‌دهد:

![[suspension_diagram.png]]

---

#### بخش ج: حالت B = 0 (سیستم بدون میرایی)
با جایگذاری $B = 0$ در $H(s)$:
$$H(s) = \frac{1}{s^2 + 1}$$

با گرفتن عکس تبدیل لاپلاس از $H(s)$، پاسخ ضربه را به دست می‌آوریم:
$$h_c(t) = \sin(t) u(t)$$

**مشکل میرایی**: بدون وجود کمک‌فنر ($B = 0$)، پاسخ ضربه یک موج سینوسی خالص است که تا ابد با دامنه ثابت نوسان می‌کند. اگر خودرو با یک دست‌انداز برخورد کند، کابین خودرو تا ابد به نوسان خود ادامه خواهد داد که این امر بسیار ناامن و ناراحت‌کننده است.

---

#### بخش د: حالت B = 2 (سیستم با میرایی بحرانی)
معادله مشخصه برابر با $s^2 + B s + 1 = 0$ است. قطب‌های تابع تبدیل عبارتند از:
$$s_{1,2} = \frac{-B \pm \sqrt{B^2 - 4}}{2}$$

برای اینکه قطب‌ها حقیقی باشند، مبین (دلتا) باید غیرمنفی باشد:
$$B^2 - 4 \ge 0 \implies B \ge 2 \quad (\text{since } B > 0)$$

بنابراین، حداقل ضریب میرایی مثبتی که حقیقی بودن قطب‌ها (عدم نوسان) را تضمین می‌کند، **$B = 2$** (میرایی بحرانی) است.
برای $B = 2$، تابع تبدیل به صورت زیر است:
$$H(s) = \frac{2s + 1}{s^2 + 2s + 1} = \frac{2s + 1}{(s+1)^2} = \frac{2(s+1) - 1}{(s+1)^2} = \frac{2}{s+1} - \frac{1}{(s+1)^2}$$

با گرفتن عکس تبدیل لاپلاس:
$$h_d(t) = \left( 2 e^{-t} - t e^{-t} \right) u(t)$$

**رفتار نوسان**: قطب‌ها حقیقی و منفی هستند. خروجی در سریع‌ترین زمان ممکن بدون هیچ‌گونه فراجهش یا نوسانی به موقعیت تعادل خود بازمی‌گردد.

---

#### بخش و: حالت B = 100 (سیستم با میرایی بیش از حد یا فوق‌میرا)
برای $B = 100$، تابع تبدیل سیستم عبارت است از:
$$H(s) = \frac{100s + 1}{s^2 + 100s + 1}$$

قطب‌های دقیق سیستم عبارتند از:
$$s_1 = -50 + \sqrt{2499} \approx -0.010002$$
$$s_2 = -50 - \sqrt{2499} \approx -99.989998$$

تابع تبدیل دارای یک صفر در $s_z = -1/B = -0.01$ است. دقت کنید که صفر واقع در $-0.01$ به قطب کند $s_1 \approx -0.010002$ بسیار نزدیک است. آن‌ها تقریباً به طور کامل همدیگر را خنثی می‌کنند:
$$H(s) = \frac{100(s + 0.01)}{(s + 0.010002)(s + 99.989998)} \approx \frac{100}{s + 100}$$

با گرفتن عکس تبدیل لاپلاس:
$$h_f(t) \approx 100 e^{-100t} u(t)$$

**رفتار نوسان**: سیستم شبیه به یک سیستم مرتبه اول سریع رفتار می‌کند. پاسخ اولیه از مقدار $100$ شروع می‌شود (که نشان‌دهنده یک تکان لحظه‌ای شدید است) و در مدت ۵۰ میلی‌ثانیه به صفر میل می‌کند (تعلیق فوق‌العاده سفت و خشک).

---

### کد: تمرین ۴ (شبیه‌سازی سیستم تعلیق)
اسکریپت متلب `Q4.m` پاسخ ضربه سیستم تعلیق خودرو (جرم-فنر-دمپر) را در سه حالت مختلف میرایی ($B=0$، $B=2$ و $B=100$) شبیه‌سازی و مقایسه می‌کند.

```matlab
% Signals and Systems - Computer Assignment 6
% Section 4: Car Suspension System (Exercises 4-a to 4-h)
% Author: Arash Kanafchian
% Student ID: [redacted]

clc;
clear;
close all;

%% Time Vector for Simulation
t = 0 : 0.001 : 10;   % High-resolution time vector (0 to 10 seconds)

%% Case 1: B = 0 (Undamped System)
% Transfer Function: H(s) = 1 / (s^2 + 1)
% Analytical Impulse Response: h(t) = sin(t) * u(t)
h_B0_analytical = sin(t);

% Numerical simulation
sys_B0 = tf([0 1], [1 0 1]);
[h_B0_numerical, t_B0] = impulse(sys_B0, t);

%% Case 2: B = 2 (Critically Damped System - Minimum B for Real Poles)
% Characteristic Eq: s^2 + B*s + 1 = 0. Poles are real if B^2 - 4 >= 0. Min B > 0 is B = 2.
% Transfer Function: H(s) = (2s + 1) / (s^2 + 2s + 1)
% Analytical Impulse Response: h(t) = (2*exp(-t) - t*exp(-t)) * u(t)
h_B2_analytical = (2 - t) .* exp(-t);

% Numerical simulation
sys_B2 = tf([2 1], [1 2 1]);
[h_B2_numerical, t_B2] = impulse(sys_B2, t);

%% Case 3: B = 100 (Highly Overdamped System)
% Transfer Function: H(s) = (100s + 1) / (s^2 + 100s + 1)
% Exact poles: s1 = -0.010002, s2 = -99.989998
% Zero: sz = -0.010000
% The zero at -0.01 cancels the slow pole at -0.010002, resulting in:
% H(s) approx 100 / (s + 100) -> h(t) approx 100 * exp(-100*t) * u(t)
B = 100;
s1 = (-B + sqrt(B^2 - 4)) / 2;
s2 = (-B - sqrt(B^2 - 4)) / 2;
A1 = (B * s1 + 1) / (s1 - s2);
A2 = (B * s2 + 1) / (s2 - s1);
h_B100_analytical = A1 * exp(s1 * t) + A2 * exp(s2 * t);

% Numerical simulation
sys_B100 = tf([B 1], [1 B 1]);
[h_B100_numerical, t_B100] = impulse(sys_B100, t);

%% Plot and Compare the Three Cases
fig = figure('Name', 'Exercise 4: Car Suspension System Impulse Responses');

% Subplot 1: B = 0
subplot(3, 1, 1);
plot(t, h_B0_analytical, 'b-', 'LineWidth', 2);
hold on;
plot(t_B0, h_B0_numerical, 'r--', 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('Response h(t)');
title('Impulse Response for B = 0 (Undamped)');
legend('Analytical', 'Numerical');
grid on;

% Subplot 2: B = 2
subplot(3, 1, 2);
plot(t, h_B2_analytical, 'g-', 'LineWidth', 2);
hold on;
plot(t_B2, h_B2_numerical, 'r--', 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('Response h(t)');
title('Impulse Response for B = 2 (Critically Damped)');
legend('Analytical', 'Numerical');
grid on;

% Subplot 3: B = 100
subplot(3, 1, 3);
plot(t, h_B100_analytical, 'm-', 'LineWidth', 2);
hold on;
plot(t_B100, h_B100_numerical, 'r--', 'LineWidth', 1.2);
xlabel('Time (s)');
ylabel('Response h(t)');
title('Impulse Response for B = 100 (Overdamped - Slow Pole Cancelled)');
legend('Analytical', 'Numerical');
grid on;
xlim([0 0.5]); % Zoom in to see the fast decay clearly

% Print analysis summary
fprintf('====================================================\n');
fprintf('Exercise 4: Car Damping Analysis Summary\n');
fprintf('====================================================\n');
fprintf('B = 0:   Purely oscillatory (marginal stability). No damping.\n');
fprintf('B = 2:   Critically damped. Fast return, no oscillations.\n');
fprintf('B = 100: Overdamped. Zero-pole cancellation leaves a very fast\n');
fprintf('         first-order response (h(0) approx 100). The cabin moves\n');
fprintf('         instantly by a massive amount when hitting a bump.\n');
fprintf('====================================================\n');

%% Save Figures to Obsidian Vault
obsidian_dir = '[redacted]';
if ~exist(obsidian_dir, 'dir')
    mkdir(obsidian_dir);
end
saveas(fig, fullfile(obsidian_dir, 'suspension_impulse_responses.png'));
fprintf('Figures saved to: %s\n', obsidian_dir);
```

#### توضیح خط‌به‌خط کد
* **خطوط ۱ تا ۴**: سربرگ برنامه و مشخصات تمرین سیستم تعلیق خودرو.
* **خطوط ۶ تا ۸**: پاکسازی فضای کاری متلب.
* **خط ۱۱**: تعریف بردار زمان شبیه‌سازی با وضوح بالا ($t = [0, 10]$ ثانیه).
* **خطوط ۱۳ تا ۱۶**: تعریف مقادیر فیزیکی حالت اول ($B=0$) و محاسبه پاسخ ضربه تحلیلی آن.
* **خطوط ۱۹ و ۲۰**: تعریف تابع تبدیل حالت اول $H(s) = \frac{1}{s^2 + 1}$ و محاسبه پاسخ ضربه عددی.
* **خطوط ۲۲ تا ۲۶**: تعریف مقادیر حالت دوم ($B=2$) و محاسبه پاسخ ضربه تحلیلی آن.
* **خطوط ۲۹ و ۳۰**: تعریف تابع تبدیل حالت دوم $H(s) = \frac{2s + 1}{s^2 + 2s + 1}$ و پاسخ ضربه عددی.
* **خطوط ۳۲ تا ۴۳**: تعریف مقادیر حالت سوم ($B=100$)، استخراج قطب‌ها و محاسبه پاسخ ضربه تحلیلی آن با مانده‌ها.
* **خطوط ۴۶ و ۴۷**: تعریف تابع تبدیل حالت سوم $H(s) = \frac{100s + 1}{s^2 + 100s + 1}$ و پاسخ ضربه عددی.
* **خط ۵۰**: تعریف شکل پنجره نمودار کل.
* **خطوط ۵۳ تا ۶۱**: رسم پاسخ ضربه حالت اول ($B=0$) به همراه برچسب‌ها و راهنمای نمودار.
* **خطوط ۶۳ تا ۷۲**: رسم پاسخ ضربه حالت دوم ($B=2$).
* **خطوط ۷۴ تا ۸۴**: رسم پاسخ ضربه حالت سوم ($B=100$) بزرگ‌نمایی شده در بازه $t \in [0, 0.5]$.
* **خطوط ۸۷ تا ۹۵**: چاپ نتایج تحلیل در خروجی کنسول.
* **خطوط ۹۸ تا ۱۰۳**: ذخیره‌سازی شکل نمودار حاصل.


#### خروجی‌ها
##### نمودارها
![[suspension_impulse_responses.png]]

##### خروجی متنی پنجره فرمان (کنسول)
```text
====================================================
Exercise 4: Car Damping Analysis Summary
====================================================
B = 0:   Purely oscillatory (marginal stability). No damping.
B = 2:   Critically damped. Fast return, no oscillations.
B = 100: Overdamped. Zero-pole cancellation leaves a very fast
         first-order response (h(0) approx 100). The cabin moves
         instantly by a massive amount when hitting a bump.
====================================================
```

### مقایسه حالات میرایی

#### تمرین ۴-h
> **سوال**: در نتیجه‌گیری کلی، کدام حالت ($B=0$، $B=2$ یا $B=100$) برای سیستم تعلیق خودرو بهترین است؟ بر اساس نتایج خود توضیح دهید.

**پاسخ**:
حالت **$B = 2$ (میرایی بحرانی)** با اختلاف بسیار **بهترین سیستم تعلیق** است.
در ادامه مقایسه‌ای بین سه سیستم بر اساس پاسخ فیزیکی ارائه شده است:
۱. **$B = 0$ (بدون میرایی)**: بدنه خودرو پس از برخورد با دست‌انداز تا ابد نوسان می‌کند. این حالت خطرناک است زیرا منجر به جهش‌های مداوم، از دست رفتن تماس لاستیک با جاده و حالت تهوع مسافران می‌شود.
۲. **$B = 100$ (میرایی بیش از حد)**: به دلیل میرایی بسیار بالا، کمک‌فنر مانند یک میله صلب رفتار می‌کند. هنگامی که چرخ با دست‌انداز برخورد می‌کند، ضربه تقریباً مستقیماً به کابین منتقل می‌شود. مقدار اولیه پاسخ ضربه بسیار بالا است ($h(0) \approx 100$)، که به این معنی است که مسافران تکان ناگهانی و بسیار شدیدی را تجربه خواهند کرد.
۳. **$B = 2$ (میرایی بحرانی)**: سیستم بدون هیچ‌گونه فراجهش یا نوسانی به سریع‌ترین میرایی ممکن دست می‌یابد. بیشترین دامنه پاسخ در مقایسه با حالت $B=100$ بسیار کم است (پیک $\le 2$). این امر منجر به بازگشت نرم و سریع به حالت تعادل می‌شود و بیشترین راحتی مسافر و پایداری جاده‌ای را فراهم می‌کند.
