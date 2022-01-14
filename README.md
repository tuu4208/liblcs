# Longest Common Substring by CUDA-C
---
 - GCC 7.5.0+
 - CMake 3.10.2+
 - CMake Curse GUI
 - CUDA library 10.0+
 - PyBind11 dev 2.0.0+
 
### Install Package
```bash
pip install git+https://gitlab.devpack.cc/Wensheng_Chen/liblcs.git
```

### Build Project
```bash
mkdir build && cd build
cmake -DBUILD_TEST=ON -DBUILD_SHARED_LIBS=ON .. # or use 'ccmake ..' to configure
make install -j
```

### Author
 - Wensheng Chen | 陳文盛 /WHQ/Wistron
    - Dept: S/W Dept. VIII (WKH), Wistron Crop.
    - Tel: +886-7-968-6868 ext. 77371
    - Mail: [wensheng_chen@wistron.com](mailto:wensheng_chen@wistron.com)

