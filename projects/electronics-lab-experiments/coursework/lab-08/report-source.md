# گزارش کار آزمایش هشتم: تقویت‌کننده‌های کلکتور مشترک و بیس مشترک

## ۱. شرح آزمایش و نتایج تجربی (Experimental & Simulation Results)

### ۸-۱) تقویت‌کننده کلکتور مشترک

۱. **طراحی مدار کلکتور مشترک (نقطه کار و محاسبات مقاومت‌ها):**
اگر 150 = $\beta$ باشد و $V_{BE} = 0.7\text{ V}$، مدار را برای داشتن بهترین عملکرد طراحی کنید (شرایط پایداری و ماکسیمم سوئینگ را در نظر بگیرید).
* **پاسخ (روند طراحی و محاسبه مقاومت‌ها):**
  برای دستیابی به بیشترین سوئینگ متقارن خطی در خروجی (امیتر)، ولتاژ مستقیم امیتر ($V_E$) در غیاب بار باید در وسط محدوده ولتاژ تغذیه یعنی $V_{CC}/2$ قرار گیرد:
  $$V_E = \frac{V_{CC}}{2} = \frac{6\text{ V}}{2} = 3\text{ V}$$
  با انتخاب مقاومت امیتر استاندارد $R_E = 1\text{ k}\Omega$، جریان مستقیم امیتر و کلکتور برابر است با:
  $$I_E = \frac{V_E}{R_E} = \frac{3\text{ V}}{1\text{ k}\Omega} = 3\text{ mA} \implies I_C \approx I_E = 3\text{ mA}$$
  جریان بیس ترانزیستور از رابطه زیر به دست می‌آید:
  $$I_B = \frac{I_C}{\beta} = \frac{3\text{ mA}}{150} = 20\text{ }\mu\text{A}$$
  ولتاژ مورد نیاز در گره بیس برای روشن کردن ترانزیستور برابر است با:
  $$V_B = V_E + V_{BE} = 3\text{ V} + 0.7\text{ V} = 3.7\text{ V}$$

  برای طراحی شبکه پیش‌ولتاژ مقسم ولتاژ بیس، مقاومت $R_1$ برابر با $10\text{ k}\Omega$ در نظر گرفته می‌شود. جریان عبوری از مقاومت $R_1$ برابر است با:
  $$I_{R1} = \frac{V_{CC} - V_B}{R_1} = \frac{6\text{ V} - 3.7\text{ V}}{10\text{ k}\Omega} = 230\text{ }\mu\text{A}$$
  جریان عبوری از مقاومت $R_2$ با کسر جریان بیس به دست می‌آید:
  $$I_{R2} = I_{R1} - I_B = 230\text{ }\mu\text{A} - 20\text{ }\mu\text{A} = 210\text{ }\mu\text{A}$$
  بنابراین، مقدار مقاومت $R_2$ برابر است با:
  $$R_2 = \frac{V_B}{I_{R2}} = \frac{3.7\text{ V}}{210\text{ }\mu\text{A}} \approx 17.62\text{ k}\Omega$$
  *(نکته: در صورتی که از جریان بیس صرف‌نظر شود، جریان مقسم ولتاژ برابر $I_{R1} \approx I_{R2}$ فرض شده و مقدار $R_2$ به صورت تقریبی برابر با $18.62\text{ k}\Omega$ محاسبه می‌شود، اما برای پایداری نقطه کار و دقت بیشتر شبیه‌سازی، مقدار دقیق‌تر یعنی $R_2 = 17.61\text{ k}\Omega$ به کار گرفته شد).*

۲. **بستن مدار روی برد بورد:**
* **شماتیک و مدل سیگنال کوچک مدار:**
![ElecLab_E8_simulation_3](figures/ElecLab_E8_simulation_3.png)![ElecLab_E8_simulation_1](figures/ElecLab_E8_simulation_1.png)

* **روابط سیگنال کوچک تقویت‌کننده کلکتور مشترک:**
  بهره ولتاژ ($A_v$):
  $$A_v = \frac{V_o}{V_s}$$

  مقاومت ورودی ($R_i$):
  $$R_i = \frac{V_{in}}{I_{in}}$$

  مقاومت خروجی ($R_o$):
  $$V_{o(p-p)} = V_{th} \times \frac{R_L}{R_o + R_L}$$

---

۳. **نقطه کار ترانزیستور (DC Operating Point):**
با توجه به محاسبات طراحی، از بین دو مقدار به دست آمده برای $R_2$، مقداری که بیشترین سازگاری را با فرض اولیه ولتاژ امیتر ($3\text{ V}$) داشت ($R_2 = 17.61\text{ k}\Omega$) برای بستن مدار انتخاب شد.

```yaml
V_B (Base Voltage):      3.678 V
V_E (Emitter Voltage):   3.010 V
V_C (Collector Voltage): 6.000 V
I_C (Collector Current): 2.987 mA
```
![ElecLab_E8_simulation_2](figures/ElecLab_E8_simulation_2.png)

۴. **مشخصات سیگنال کوچک (AC Analysis):**
با استخراج مقادیر پیک‌تا‌پیک (Peak-to-Peak) از روی خطوط کرسر شبیه‌سازی، پارامترهای سیگنال کوچک مدار به شرح زیر محاسبه شدند:

#### الف) بهره ولتاژ ($A_v$)
با توجه به مقادیر تفاضلی ثبت شده در بخش Probe Cursor نمودارها:
![ElecLab_E8_v_input_1](figures/ElecLab_E8_v_input_1.png)
![ElecLab_E8_v_output](figures/ElecLab_E8_v_output.png)
* **ولتاژ پیک‌تا‌پیک ورودی در گره بیس :**
	$V_{in(p-p)} = 171.411\text{ mV}$
* **ولتاژ پیک‌تا‌پیک خروجی روی بار :**
	 $V_{o(p-p)} = 167.877\text{ mV}$

$$A_v = \frac{V_{o(p-p)}}{V_{in(p-p)}} = \frac{167.877\text{ mV}}{171.411\text{ mV}} \approx 0.9794$$

#### ب) مقاومت ورودی ($R_i$)
برای محاسبه مقاومت ورودی، ولتاژ پیک‌تا‌پیک بیس بر جریان پیک‌تا‌پیک ورودی خازن تقسیم می‌شود:![ElecLab_E8_I_input](figures/ElecLab_E8_I_input.png)
* **ولتاژ پیک‌تا‌پیک ورودی:** $V_{in(p-p)} = 171.411\text{ mV}$
* **جریان پیک‌تا‌پیک ورودی:**
	   $I_{in(p-p)} = 2 \times 13.998\text{ }\mu\text{A} = 27.996\text{ }\mu\text{A}$

$$R_i = \frac{V_{in(p-p)}}{I_{in(p-p)}} = \frac{171.411\text{ mV}}{27.996\text{ }\mu\text{A}} \approx 6.123\text{ k}\Omega$$

#### ج) مقاومت خروجی ($R_o$)
با توجه به جریان پیک‌تا‌پیک عبوری از مقاومت بار ($R_L = 1\text{ k}\Omega$) در نمودار:

* **جریان پیک‌تا‌پیک خروجی بار:**
	 $I_{o(p-p)} = 2 \times 82.997\text{ }\mu\text{A} = 165.994\text{ }\mu\text{A}$
* **ولتاژ منبع تئوریک خروجی (ولتاژ مدار باز بیس):**
	 $V_{th} = 171.411\text{ mV}$

با استفاده از مدار معادل تونن در خروجی:
$$V_{o(p-p)} = V_{th} \times \frac{R_L}{R_o + R_L}$$
$$167.877\text{ mV} = 171.411\text{ mV} \times \frac{1\text{ k}\Omega}{R_o + 1\text{ k}\Omega}$$
$$R_o + 1\text{ k}\Omega = \frac{171.411\text{ mV}}{167.877\text{ mV}} \times 1\text{ k}\Omega \approx 1.02105\text{ k}\Omega$$
$$R_o \approx 21.05\text{ }\Omega$$

```yaml
A_v (بهره ولتاژ): 0.979
R_i (مقاومت ورودی): 6.12 kΩ
R_o (مقاومت خروجی): 21.05 Ω
```

* **بررسی ماکسیمم سوئینگ خروجی (Maximum Swing Analysis):**
جهت تعیین محدوده قطع و اشباع (با بار و بدون بار)، دامنه سیگنال ورودی ($V_s$) به تدریج افزایش یافت تا اولین نشانه‌های بریدگی (Clipping) یا اعوجاج در پیک‌های مثبت و منفی آشکار شود. سطوح ولتاژ مرزی با استفاده از کرسر اندازه‌گیری شدند.

۵. **حالت بدون مقاومت بار ($R_L = \infty$):**
در حالت بدون بار (No-Load)، تعیین ماکسیمم سوئینگ خطی و ولتاژهای قطع و اشباع بر اساس نمودارهای زیر انجام شد:

![ElecLab_E8_Vs_3_5_noload](figures/ElecLab_E8_Vs_3_5_noload.png)
*شکل ۴-۱: خروجی در دامنه منبع 3.5V در حالت بدون بار - شکل موج خروجی کاملاً سینوسی و بدون هرگونه صاف‌شدگی در پیک‌ها باقی مانده است. طبق خطوط کرسر، میزان جابجایی پیک‌تا‌پیک موج بدون اعوجاج برابر با 5.0745 ولت است که نشان‌دهنده حد بالای ماکسیمم سوئینگ خطی خروجی در غیاب مقاومت بار است.*

```yaml
ماکسیمم سوئینگ پیک‌تا‌پیک خطی (بدون بار): 5.0745 V
```

![ElecLab_E8_first_noload_satandcut](figures/ElecLab_E8_first_noload_satandcut.png)
_شکل ۴-۲: نمودار نهایی اشباع و قطع در حالت بدون بار جهت استخراج سطوح فیزیکی ولتاژ مرزها_

طبق نمودار بریدگی کامل بدون بار (![ElecLab_E8_first_noload_satandcut](figures/ElecLab_E8_first_noload_satandcut.png))، شکل موج خروجی در هر دو نیم‌سیکل مثبت و منفی دچار بریدگی متقارن شده است. سطوح ولتاژ قطع و اشباع استخراج‌شده توسط کرسرها به شرح زیر است:
- **مرز بالایی (پیک مثبت - Saturation):** $A1 = 3.0514\text{ V}$
- **مرز پایینی (پیک منفی - Cutoff):** $A2 = -2.9387\text{ V}$

```yaml
دامنه اشباع نهایی (بدون بار): +3.0514 V
دامنه قطع نهایی (بدون بار): -2.9387 V
```

۶. **حالت با مقاومت بار ($R_L = 1\text{k}\Omega$):**
با افزایش تدریجی دامنه ولتاژ منبع ($V_s$)، رفتار موج خروجی پایش گردید:

![ElecLab_E8_Vs_1_8_cursor](figures/ElecLab_E8_Vs_1_8_cursor.png)
_شکل ۴-۳: خروجی در دامنه منبع 1.8V - عدم وجود صاف‌شدگی در پیک منفی نشان‌دهنده ماکسیمم سوئینگ بدون خطای مدار در حالت باردار است._

![ElecLab_E8_Vs_1_85](figures/ElecLab_E8_Vs_1_85.png)
_شکل ۴-۴: خروجی در دامنه منبع 1.85V - آغاز اولین نشانه‌های جزئی صاف شدن (Flattening) در پیک منفی._

![ElecLab_E8_Vs_1_9](figures/ElecLab_E8_Vs_1_9.png)
_شکل ۴-۵: خروجی در دامنه منبع 1.9V - افزایش اعوجاج و پهن شدن نیم‌سیکل منفی موج خروجی._

![ElecLab_E8_Vs_2](figures/ElecLab_E8_Vs_2.png)
_شکل ۴-۶: خروجی در دامنه منبع 2.0V - افزایش بریدگی و عریض‌تر شدن ناحیه تخت در نیم‌سیکل منفی._

![ElecLab_E8_Vs_2_1](figures/ElecLab_E8_Vs_2_1.png)
_شکل ۴-۷: خروجی در دامنه منبع 2.1V - شروع فشرده شدن و اعوجاج در پیک مثبت علاوه بر پیک منفی._

![ElecLab_E8_Vs_2_5](figures/ElecLab_E8_Vs_2_5.png)
_شکل ۴-۸: خروجی در دامنه منبع 2.5V - تشدید بریدگی در پیک منفی._

![ElecLab_E8_first_load_satandcut](figures/ElecLab_E8_first_load_satandcut.png)
_شکل ۴-۹: خروجی در دامنه منبع 3V - نمودار نهایی اشباع و قطع کامل در حالت باردار (With Load)._

در دامنه منبع $V_s = 1.8\text{ V}$، مدار در آستانه بریدگی قرار داشته و خروجی فاقد اعوجاج است که نشان‌دهنده ماکسیمم سوئینگ خطی است. با افزایش دامنه به بیش از $1.85\text{ V}$، نیم‌سیکل منفی خروجی به دلیل محدودیت تخلیه خازن روی بار ($R_L = 1\text{ k}\Omega$) دچار بریدگی (Flattening) می‌شود.

- **مرز بالایی (پیک مثبت):** $A1 = 3.0436\text{ V}$
- **مرز پایینی (پیک منفی):** $A2 = -1.4706\text{ V}$

```yaml
دامنه اشباع (با بار): +3.0436 V
دامنه قطع (با بار): -1.4706 V
```

---

### ۸-۲) تقویت‌کننده بیس مشترک با بار بزرگ

۱. **طراحی مدار بیس مشترک (نقطه کار و محاسبات مقاومت‌ها):**
اگر 150 = $\beta$ باشد و $V_{BE} = 0.7\text{ V}$، مدار را برای داشتن بهترین عملکرد طراحی کنید (شرایط پایداری و ماکسیمم سوئینگ را در نظر بگیرید).
* **پاسخ (تحلیل تئوری و محاسبه نقطه کار):**
  در آرایش بیس مشترک پیاده‌سازی شده، مقادیر مقاومت‌ها به صورت $R_1 = 10\text{ k}\Omega$، $R_2 = 2\text{ k}\Omega$، $R_E = 100\text{ }\Omega$ و $R_C = 1\text{ k}\Omega$ انتخاب شده‌اند. برای تحلیل تئوری نقطه کار و پایداری آن:

  الف) **معادل تونن بیس مدار:**
  $$V_{th} = V_{CC} \times \frac{R_2}{R_1 + R_2} = 6\text{ V} \times \frac{2\text{ k}\Omega}{10\text{ k}\Omega + 2\text{ k}\Omega} = 1.0\text{ V}$$
  $$R_{th} = R_1 \parallel R_2 = \frac{10\text{ k}\Omega \times 2\text{ k}\Omega}{10\text{ k}\Omega + 2\text{ k}\Omega} \approx 1.67\text{ k}\Omega$$

  ب) **اعمال KVL در حلقه بیس-امیتر:**
  $$V_{th} = I_B R_{th} + V_{BE} + I_E R_E$$
  با جایگذاری $I_E = (\beta + 1)I_B$ جریان بیس به دست می‌آید:
  $$I_B = \frac{V_{th} - V_{BE}}{R_{th} + (\beta + 1)R_E} = \frac{1.0\text{ V} - 0.7\text{ V}}{1.67\text{ k}\Omega + 151 \times 100\text{ }\Omega} = \frac{0.3\text{ V}}{16.77\text{ k}\Omega} \approx 17.89\text{ }\mu\text{A}$$

  ج) **محاسبه جریان‌ها و ولتاژهای نقطه کار (Q-Point):**
  $$I_C = \beta I_B = 150 \times 17.89\text{ }\mu\text{A} \approx 2.68\text{ mA} \implies I_E \approx 2.70\text{ mA}$$
  $$V_B = V_{th} - I_B R_{th} = 1.0\text{ V} - (17.89\text{ }\mu\text{A} \times 1.67\text{ k}\Omega) \approx 0.97\text{ V}$$
  $$V_E = V_B - V_{BE} = 0.97\text{ V} - 0.7\text{ V} = 0.27\text{ V}$$
  $$V_C = V_{CC} - I_C R_C = 6\text{ V} - 2.68\text{ mA} \times 1\text{ k}\Omega = 3.32\text{ V}$$
  $$V_{CE} = V_C - V_E = 3.32\text{ V} - 0.27\text{ V} = 3.05\text{ V}$$

  *(تحلیل ماکسیمم سوئینگ: ولتاژ کلکتور در حالت سکون $V_C = 3.32\text{ V}$ است که تقریباً در وسط محدوده فعال ترانزیستور یعنی بین ولتاژ تغذیه $6\text{ V}$ و آستانه اشباع $V_E + V_{CE,sat} \approx 0.47\text{ V}$ قرار گرفته و شرایط ماکسیمم سوئینگ متقارن خروجی را به خوبی برآورده می‌سازد).*

۲. مدار را بر روی برد بورد ببندید.
* **پاسخ:** ![ElecLab_E8_working_point_second](figures/ElecLab_E8_working_point_second.png)
_شکل ۵-۱: شماتیک مداری تقویت‌کننده بیس مشترک_

۳. نقطه کار ترانزیستور را اندازه گیری کنید.
![ElecLab_E8_schematic_1](figures/ElecLab_E8_schematic_1.png)
_شکل ۵-۲: ولتاژها و جریان‌های مستقیم (DC) گره‌های مدار جهت تعیین نقطه کار ترانزیستور_

مقادیر استخراج‌شده برای نقطه کار به شرح زیر است:
```yaml
V_B (Base Voltage):      984.2 mV
V_E (Emitter Voltage):   314.6 mV
V_C (Collector Voltage): 2.878 V
I_C (Collector Current): 3.122 mA
```

۴. یک سیگنال سینوسی با فرکانس 10kHz و دامنه صد میلی ولت به مدار اعمال کنید و گین ولتاژ، مقاومت ورودی، مقاومت خروجی مدار را به دست آورید.
* **پاسخ:** پارامترهای سیگنال کوچک تقویت‌کننده بیس مشترک با استفاده از مقادیر پیک‌تا‌پیک استخراج‌شده از شبیه‌سازی به شرح زیر محاسبه می‌شوند:

#### الف) بهره ولتاژ ($A_v$)
![ElecLab_E8_gain_second](figures/ElecLab_E8_gain_second.png)
_شکل ۵-۳: شکل موج ولتاژهای ورودی و خروجی سیگنال کوچک جهت محاسبه بهره_
- **ولتاژ پیک‌تا‌پیک ورودی (گره امیتر):** $V_{in(p-p)} = 19.996\text{ mV}$
- **ولتاژ پیک‌تا‌پیک خروجی با بار ($R_L = 2\text{ k}\Omega$):** $V_{o(p-p),\text{loaded}} = 836.588\text{ mV}$

$$A_v = \frac{V_{o(p-p),\text{loaded}}}{V_{in(p-p)}} = \frac{836.588\text{ mV}}{19.996\text{ mV}} \approx 41.84$$

#### ب) مقاومت ورودی ($R_i$)
![ElecLab_E8_R_input_second](figures/ElecLab_E8_R_input_second.png)
_شکل ۵-۴: شکل موج ولتاژ ورودی و جریان خازن ورودی جهت تعیین مقاومت ورودی مدار_
- **ولتاژ پیک‌تا‌پیک ورودی:** $V_{in(p-p)} = 19.996\text{ mV}$
- **جریان پیک‌تا‌پیک ورودی:** $I_{in(p-p)} = 2.7342\text{ mA}$

$$R_i = \frac{V_{in(p-p)}}{I_{in(p-p)}} = \frac{19.996\text{ mV}}{2.7342\text{ mA}} \approx 7.31\text{ }\Omega$$

#### ج) مقاومت خروجی ($R_o$)
![ElecLab_E8_R_output_second](figures/ElecLab_E8_R_output_second.png)
_شکل ۵-۵: شکل موج ولتاژ خروجی و جریان بار جهت محاسبه مقاومت خروجی با مدل تونن_
- **ولتاژ پیک‌تا‌پیک خروجی در حالت بدون بار (مدار باز):** $V_{o(p-p),\text{open}} = 1.235\text{ V}$
- **ولتاژ پیک‌تا‌پیک خروجی با بار ($R_L = 2\text{ k}\Omega$):** $V_{o(p-p),\text{loaded}} = 836.588\text{ mV}$

با استفاده از مدل معادل خروجی و رابطه تقسیم ولتاژ:
$$V_{o(p-p),\text{loaded}} = V_{o(p-p),\text{open}} \times \frac{R_L}{R_o + R_L}$$
$$836.588\text{ mV} = 1.235\text{ V} \times \frac{2\text{ k}\Omega}{R_o + 2\text{ k}\Omega}$$
$$R_o + 2\text{ k}\Omega = \frac{1.235\text{ V}}{836.588\text{ mV}} \times 2\text{ k}\Omega \approx 2.952\text{ k}\Omega \implies R_o \approx 952\text{ }\Omega$$

```yaml
A_v (بهره ولتاژ): 41.84
R_i (مقاومت ورودی): 7.31 Ω
R_o (مقاومت خروجی): 952 Ω
```

* **روش تجربی تعیین ماکسیمم سوئینگ خروجی بیس مشترک:**
برای تعیین محدوده قطع و اشباع، دامنه ولتاژ منبع ($V_s$) به تدریج افزایش یافت تا مرزهای فیزیکی تغییر شکل و صاف شدن موج مشخص شود. مقادیر حد آستانه و بریدگی نهایی به شرح زیر است:

۵. با افزایش دامنه سیگنال ورودی، دامنه قطع و اشباع خروجی را به دست آورید (بدون احتساب مقاومت بار).
* **پاسخ:** در حالت بدون بار (No-Load)، دامنه منبع ورودی افزایش یافت تا رفتار سقف و کف ولتاژ مدار مشخص شود:
![ElecLab_E8_second_noload_satandcut](figures/ElecLab_E8_second_noload_satandcut.png)
_شکل ۵-۶: نمودار اشباع و قطع خروجی در حالت بدون بار (No-Load) تقویت‌کننده بیس مشترک_

با توجه به مقادیر دقیق ثبت شده توسط خطوط کرسر بر روی نواحی تخت موج خروجی:
- **مرز بالایی (پیک مثبت - Cutoff):** $A1 = 3.1204\text{ V}$
- **مرز پایینی (پیک منفی - Saturation):** $A2 = -2.9329\text{ V}$

```yaml
دامنه قطع نهایی (بدون بار): +3.1204 V
دامنه اشباع نهایی (بدون بار): -2.9329 V
```

۶. با افزایش دامنه سیگنال ورودی، دامنه قطع و اشباع خروجی را به دست آورید (با احتساب مقاومت بار).
* **پاسخ:** با اتصال مقاومت بار $R_L = 2\text{ k}\Omega$ و اعمال سیگنال با دامنه بالا، اعوجاج و بریدگی شدید در نیم‌سیکل‌ها پایش شد:
![ElecLab_E8_second_load_satandcut](figures/ElecLab_E8_second_load_satandcut.png)
_شکل ۵-۷: نمودار نهایی بریدگی، اشباع و قطع کامل خروجی در حالت باردار (With Load)_

بر اساس خطوط کرسر تنظیم شده در شکل فوق، سطوح ولتاژ مرزی قطع و اشباع کامل فیزیکی عبارتند از:
- **مرز بالایی (پیک مثبت - Cutoff):** $A1 = 2.0813\text{ V}$
- **مرز پایینی (پیک منفی - Saturation):** $A2 = -2.9132\text{ V}$

```yaml
دامنه قطع (با بار): +2.0813 V
دامنه اشباع (با بار): -2.9132 V
```

---

## ۲. مقایسه و نتیجه‌گیری (Comparison & Analysis)

### Table 8-1: Comparison of Amplifier Parameters

<table style="width:100%; border-collapse: collapse; margin: 20px 0; text-align: center; color: var(--text-normal); border: 1px solid var(--border-color);">
  <thead>
    <tr style="background-color: var(--background-secondary); border-bottom: 2px solid var(--border-color);">
      <th style="padding: 12px; text-align: left; border: 1px solid var(--border-color);">Amplifier Type</th>
      <th style="padding: 12px; border: 1px solid var(--border-color);">Voltage Gain (Av)</th>
      <th style="padding: 12px; border: 1px solid var(--border-color);">Input Resistance (Ri)</th>
      <th style="padding: 12px; border: 1px solid var(--border-color);">Output Resistance (Ro)</th>
    </tr>
  </thead>
  <tbody>
    <tr style="border-bottom: 1px solid var(--border-color);">
      <td style="padding: 12px; text-align: left; font-weight: bold; border: 1px solid var(--border-color);">Common-Collector (CC)</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">1.00 (unloaded)<br>0.979 (loaded)</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">6.12 kΩ</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">21.05 Ω</td>
    </tr>
    <tr style="border-bottom: 1px solid var(--border-color);">
      <td style="padding: 12px; text-align: left; font-weight: bold; border: 1px solid var(--border-color);">Common-Base (CB)</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">61.76 (unloaded)<br>41.84 (loaded)</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">7.31 Ω</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">952 Ω</td>
    </tr>
    <tr style="border-bottom: 1px solid var(--border-color);">
      <td style="padding: 12px; text-align: left; font-weight: bold; border: 1px solid var(--border-color);">Common-Emitter (CE)</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">-10.17</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">767.72 Ω</td>
      <td style="padding: 12px; border: 1px solid var(--border-color);">677.34 Ω</td>
    </tr>
  </tbody>
</table>

**تحلیل و نتیجه‌گیری:**
مقایسه پارامترهای شبیه‌سازی نشان‌دهنده ویژگی‌های منحصر‌به‌فرد هر توپولوژی است:
۱. **تقویت‌کننده کلکتور مشترک (Common-Collector):** بهره ولتاژ نزدیک به یک، مقاومت ورودی بالا و مقاومت خروجی بسیار پایین دارد. این ویژگی‌ها آن را به گزینه‌ای ایده‌آل برای بافر ولتاژ و تطبیق امپدانس میان منابع امپدانس بالا و بارهای امپدانس پایین تبدیل می‌کند.
۲. **تقویت‌کننده بیس مشترک (Common-Base):** دارای مقاومت ورودی بسیار کم، مقاومت خروجی متوسط و بهره ولتاژ بالا است. این آرایش به دلیل عدم وجود اثر میلر، پهنای باند وسیعی داشته و عمدتاً در تقویت‌کننده‌های فرکانس بالا کاربرد دارد.
۳. **تقویت‌کننده امیتر مشترک (Common-Emitter):** بهره ولتاژ مناسب و امپدانس‌های ورودی و خروجی متوسط ارائه می‌دهد و به عنوان تقویت‌کننده ولتاژ عمومی در مدارات آنالوگ به کار می‌رود.

### Table 8-2: Comprehensive Summary of Extracted Simulation Parameters

<table style="width:100%; border-collapse: collapse; margin: 20px 0; text-align: center; color: var(--text-normal); border: 1px solid var(--border-color);">
  <thead>
    <tr style="background-color: var(--background-secondary); border-bottom: 2px solid var(--border-color);">
      <th style="padding: 12px; text-align: left; border: 1px solid var(--border-color);">Configuration Parameter</th>
      <th style="padding: 12px; border: 1px solid var(--border-color);">Common-Collector (CC) Stage</th>
      <th style="padding: 12px; border: 1px solid var(--border-color);">Common-Base (CB) Stage</th>
    </tr>
  </thead>
  <tbody>
    <tr style="background-color: var(--background-secondary); font-weight: bold;">
      <td colspan="3" style="padding: 8px; text-align: left; border: 1px solid var(--border-color);">1. DC Bias Operating Point (Q-Point)</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Base Voltage (VB)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">3.678 V</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">984.2 mV</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Emitter Voltage (VE)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">3.010 V</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">314.6 mV</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Collector Voltage (VC)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">6.000 V</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">2.878 V</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Collector Current (IC)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">2.987 mA</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">3.122 mA</td>
    </tr>
    <tr style="background-color: var(--background-secondary); font-weight: bold;">
      <td colspan="3" style="padding: 8px; text-align: left; border: 1px solid var(--border-color);">2. AC Small-Signal Parameters</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Voltage Gain (Av)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">1.00 (unloaded)<br>0.979 (loaded)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">61.76 (unloaded)<br>41.84 (loaded)</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Input Resistance (Ri)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">6.12 kΩ</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">7.31 Ω</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Output Resistance (Ro)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">21.05 Ω</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">952 Ω</td>
    </tr>
    <tr style="background-color: var(--background-secondary); font-weight: bold;">
      <td colspan="3" style="padding: 8px; text-align: left; border: 1px solid var(--border-color);">3. Symmetrical & Saturated Swing Limits</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Max Symmetrical Swing (Peak-to-Peak)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">5.075 V (unloaded)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">— (unloaded)</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Unloaded Peak A1 (Positive Peak)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">+3.051 V (Saturation)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">+3.120 V (Cutoff)</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Unloaded Peak A2 (Negative Peak)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">-2.939 V (Cutoff)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">-2.933 V (Saturation)</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Loaded Peak A1 (Positive Peak)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">+3.044 V (Saturation)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">+2.081 V (Cutoff)</td>
    </tr>
    <tr>
      <td style="padding: 10px; text-align: left; border: 1px solid var(--border-color);">Loaded Peak A2 (Negative Peak)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">-1.471 V (Cutoff)</td>
      <td style="padding: 10px; border: 1px solid var(--border-color);">-2.913 V (Saturation)</td>
    </tr>
  </tbody>
</table>


عکس نسخه های unloaded موجود نیست
