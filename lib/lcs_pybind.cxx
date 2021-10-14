#include <pybind11/pybind11.h>
#include <pybind11/stl.h>
#include "lcs.h"

PYBIND11_MODULE(PYBIND11_MODULE_NAME, m)
{
    m.doc() = "Longest common substring library by CUDA-C";
    pybind11::class_<TextsArray>(m, "TextsArray")
        .def(pybind11::init<const std::vector<std::wstring>>())
        .def_readonly("size", &TextsArray::size,
                      "Number of texts/ length of list strings\n"
                      "")
        .def("lengths", &TextsArray::get_lengths,
             "Lengths of every text (list of size_t) in texts array")
        .def("texts", &TextsArray::get_texts,
             "Get texts array (list of str) from 2D wchar_t pointer in C");
    // .def("__repr__", &TextsArray::__repr__)
    // .def("__getitem__", &TextsArray::__getitem__);
    m.def("drop_repeat", &drop_repeat,
          "Drop repeat for longest common substring");
    m.def("drop_repeat_batch", &drop_repeat_batch,
          "Batching drop repeat for longest common substring");
}
