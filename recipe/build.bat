:: FFTW on Windows has its thread functions inside fftw3.lib and no fftw3_threads.lib: the threads library the
:: build looks for is named as fftw3.lib itself. The unit tests are not built: they are not part of the package
:: and several use POSIX headers that Visual C++ does not have.
:: The Python of the host environment is named: left to itself CMake takes the newest Python registered on the
:: machine, and the module was linked against the python3xx.dll of that one.
cmake -B build -G "Ninja" --preset windows_conda_raspalib %CMAKE_ARGS% -DFFTW3_THREADS_LIBRARY:FILEPATH=%LIBRARY_LIB%\fftw3.lib -DBUILD_TESTING=OFF -DPython_EXECUTABLE=%PYTHON% -DPython_ROOT_DIR=%PREFIX% -DPython_FIND_REGISTRY=NEVER -DPython_FIND_STRATEGY=LOCATION -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=%PREFIX% -DCMAKE_POLICY_VERSION_MINIMUM=3.32
if errorlevel 1 exit 1
cmake --build build --config Release -v
if errorlevel 1 exit 1
 cmake --install build --config Release -v
if errorlevel 1 exit 1
