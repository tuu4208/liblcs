git clone -b v3.14.0 https://github.com/Kitware/CMake.git /tmp/CMake
git clone https://github.com/pybind/pybind11.git /tmp/pybind11

thread=$(expr $(nproc) - 1)
cd /tmp/CMake && ./bootstrap && make -j$thread && make install && cd -
mkdir /tmp/pybind11/build
cd /tmp/pybind11/build && cmake .. && make -j$thread && make install && cd -
rm -rf /tmp/CMake /tmp/pybind11
