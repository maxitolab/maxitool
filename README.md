# maxitool (BETA)

> [!WARNING]
> **MaxiTool is in BETA.** Report any problem or a suggested improvement to MaxiTool 🙌 [Issues](https://github.com/maxitolab/maxitool/issues).<br>
**MaxiTool está en BETA.** Avisanos de cualquier error que tengas o mejora que creas que necesite MaxiTool 🐱‍🚀

Free and open-source Windows utility: install apps, apply performance and privacy tweaks, and access handy shortcuts, all in one place.

![MaxiTool en modo oscuro y claro / MaxiTool in dark and light mode](assets/maxitool-oscuro-y-claro.jpg)

## 🚀 Quick Start / Inicio rápido

MaxiTool needs to run as **Administrator** because it makes system-wide changes.  
MaxiTool necesita ejecutarse como **Administrador** porque hace cambios en todo el sistema.

Open **PowerShell** or **Terminal** as Administrator and run:  
Abre **PowerShell** o **Terminal** como Administrador y ejecuta:

```powershell
irm https://raw.githubusercontent.com/maxitolab/maxitool/main/maxitool.ps1 | iex
```

### How to open an admin terminal / Cómo abrir una terminal de administrador

- **Start menu / Menú Inicio:** right-click **Start** → **Terminal (Admin)** or **Windows PowerShell (Admin)**.  
  Clic derecho en **Inicio** → **Terminal (Administrador)** o **Windows PowerShell (Administrador)**.
- **Search / Búsqueda:** press the **Windows** key, type `PowerShell` or `Terminal` and press **Ctrl + Shift + Enter**.  
  Pulsa la tecla **Windows**, escribe `PowerShell` o `Terminal` y pulsa **Ctrl + Shift + Enter**.


## 🛡️ Windows Defender flags it as a virus? / ¿Windows Defender lo marca como virus?

<img width="380" alt="Windows Defender: Trojan:Win32/Commando.B!ml (false positive / falso positivo)" src="https://github.com/user-attachments/assets/41dd04da-cd36-4b0d-97e6-d91a653b9a71" />

Windows Defender may show **`Trojan:Win32/Commando.B!ml`** when you run MaxiTool. **It is a false positive.**  
Windows Defender puede mostrar **`Trojan:Win32/Commando.B!ml`** al ejecutar MaxiTool. **Es un falso positivo.**

- The `!ml` ending means it was flagged by Defender's machine-learning model because the script *looks like* other tools that download and run PowerShell and change system settings. No real malware was found.  
  El `!ml` significa que lo ha detectado la inteligencia artificial de Defender porque el script *se parece* a otras herramientas que descargan y ejecutan PowerShell y cambian ajustes del sistema. No ha encontrado ningún virus real.
- The same happens to other open-source PowerShell tools such as WinUtil.  
  Les pasa también a otras herramientas de código abierto como WinUtil.
- **We have already reported it to Microsoft** as a false positive. Once they review it, the warning will disappear for everyone.  
  **Ya lo hemos reportado a Microsoft** como falso positivo. Cuando lo revisen, el aviso desaparecerá para todos.
- All the code is public in [`maxitool.ps1`](maxitool.ps1): you can read every line before running it.  
  Todo el código es público en [`maxitool.ps1`](maxitool.ps1): puedes leer cada línea antes de ejecutarlo.

If you trust it: **Windows Security → Virus & threat protection → Protection history**, select the detection and choose **Allow on device**. If you have doubts, wait until Microsoft removes it or ask in [Issues](https://github.com/maxitolab/maxitool/issues).  
Si confías: **Seguridad de Windows → Protección contra virus y amenazas → Historial de protección**, elige el aviso y pulsa **Permitir en el dispositivo**. Si tienes dudas, espera a que Microsoft lo quite o pregunta en [Issues](https://github.com/maxitolab/maxitool/issues).


## ⭐ Support MaxiTool / Apoya MaxiTool

If MaxiTool helped you, please **give it a star ⭐** at the top of this page. It's free, takes one second and helps more people find the project.  
Si MaxiTool te ha servido, **dale una estrella ⭐** arriba en esta página. Es gratis, tardas un segundo y ayuda a que más gente encuentre el proyecto.

You can also help by sharing it, reporting bugs or suggesting improvements in [Issues](https://github.com/maxitolab/maxitool/issues).  
También puedes ayudar compartiéndolo, avisando de errores o proponiendo mejoras en [Issues](https://github.com/maxitolab/maxitool/issues).

### 📈 Star History

[![Star History Chart](https://api.star-history.com/svg?repos=maxitolab/maxitool&type=Date)](https://star-history.com/#maxitolab/maxitool&Date)
