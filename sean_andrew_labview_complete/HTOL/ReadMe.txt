To execute a HTOL test:


Managing LabVIEW software:
The HTOL Executable can be run from any computer as long as labview runtime is installed. If edits need to be made to the HTOL collection software, then you will need labview community edition. If you need to put this software on the older computer, then you will have to have labview community version 2019, where you can then go to tools --> build application as .exe. If the version of the program you are trying to edit is newer than 2019, open the file and go to file --> save for previous version, then open this version of the file in labview 2019.

Running the HTOL LabVIEW Application:
There are a number of parameters that can be set on the HTOL application itself. Before the program can be run, a test duration must be set - I reccomend setting this to far longer than you need it to be set, as you can always stop it manually for this test. Vcc needs to be set to whatever voltage the load is set to in order to provide the most accurate real time results and to ensure that temperature control is correct. You can also change the output range of the PI controller for reference voltage by setting the 'output range'. Keep in mind when doing this that increasing the voltage from default 0.2V will result in a much more volatile control voltage.

Once these parameters are set, you are about ready to begin the test. Make sure you name the test and do not change the name before you are done testing this device, as you may be stopping the test, and renaming it will cause the data to go into a new file rather than be appended to the original. You can run the program to make sure it is working, then set your test duration and press collect data, and when it is on then you can turn on the board power and load power supplies. You should see he Temperature and VSNS rise and then stable out as temperature settles at 150 C. 

At any time you can pause the test by stopping the program - which is done periodically to go curve trace - and then resume again with no penalty to data collection, just make sure that the collect data button is always on (green) when you want to be collecting data (whenever the test is running and voltage is being applied to the DUT).

When the test has finished its duration or you stop it, a .csv and .txt file will appear on the applicaiton's default directory (likely the parent folder of wherever you have stored the application) with your data.

Processing HTOL Data:
HTOL data can be taken into matlab and run using the provided script by replacing the file name at the beginning with the name of the data you wish to run (.csv version preferrably). The matlab script will ask for Vcc (your load voltage) and mV_per_A (this value depends on the number of voltage sensing resistors, which as Andrew and Sean left it has a scale factor of 20 i.e. two resisotrs were soldered on). Plots will then be provided for data. Images for each plot will also be saved in the local matlab directory for conviencence.