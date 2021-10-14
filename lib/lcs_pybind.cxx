#include <pybind11/pybind11.h>
#include "lcs.h"

PYBIND11_MODULE(PYBIND11_MODULE_NAME, m)
{
    m.doc() = "Longest common substring library by CUDA-C";
    m.def("drop_repeat", &drop_repeat,
          "Drop repeat for longest common substring");
    m.def("drop_repeat_batch", &drop_repeat_batch,
          "Batching drop repeat for longest common substring");
}
