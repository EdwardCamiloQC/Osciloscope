<h1>
    OSCILLOSCOPE
</h1>

<p align="center">
    <img src="./resources/images/AppOsc.png">
</p>

https://www.youtube.com/playlist?list=PLEoHO-IssPPAtG2c3IKp_-9pR1gyZFhW2

## DESCRIPTION
This project borns from the need for an affordable, versatile and easy-to-opearte oscilloscope, also it is open-source, for  to observe the voltage signals and analyze their spectrums in real time. Thereby providing an option for anyone who lacks an expensive instrument for their electronics laboratory.

It currently works with four signals, depending on the external device.

If you want to use it, follow the steps below...

## INSTALATION
Verify the architecture:  
```dpkg --print-architecture```

Check libGL and libGLES
```ldconfig -p | grep -E "libGL\.so|libGLES"```  
```es2_info | grep GL_VERSION```  ```es2_info | grep GL_SHADING_LANGUAGE_VERSION```  
```glxinfo -B | grep "OpenGL ES"```

Update the repositories:  
```sudo apt update```

Check for the availability of GTK3 and GTK4:  
```apt-cache policy libgtk-3-0 libgtk-4-1```

Import public key:  
```gpg --import clave-publica-osc.asc```

Install the most recent candidate according to its architecture.  
//~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Download one package:  

Osciloscope-vX.X.X-gtkX-XXXXX.deb  

Verification:  
```gpg --verify SHA256SUMS_osc_vX_X_X.asc SHA256SUMS_osc_vX_X_X```  
```sha256sum --check SHA256SUMS_osc_vX_X_X```

Install the correspond package:  
```sudo apt install ./Osciloscope-vX.X.X-gtkX-XXXXX.deb```  


<p align="center">
    <img src="./resources/logos/logo.png">
</p>
