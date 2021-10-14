#include <pybind11/pybind11.h>
#include "lcs.h"

PYBIND11_MODULE(lcs, m)
{
    m.doc() = "Longest common substring library by CUDA-C";
    m.def("drop repeat", &drop_repeat,
          "Drop repeat for longest common substring");
    m.def("drop repeat batch", &drop_repeat_batch,
          "Batching drop repeat for longest common substring");
}
