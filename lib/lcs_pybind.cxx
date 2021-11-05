#include <pybind11/iostream.h>
#include <pybind11/pybind11.h>
#include <pybind11/stl.h>
#include "lcs.h"

PYBIND11_MODULE(PYBIND11_MODULE_NAME, m)
{
    m.doc() =
        "Longest common substring library by CUDA-C++\n"
        "============================================\n\n"
        "**pylcs** is a Python package providing fast designed to make working "
        "**Longest Common Substring** algorithm. It use list of string data "
        "type for container, that is simple to use in Python. It backends on "
        "CUDA-C++ and only available in Python.\n\n";
    pybind11::class_<TextsArray>(m, "TextsArray")
        .def(pybind11::init<const std::vector<std::wstring>>(),
             "Return a TextsArray contain the text array from list of str.\n\n"
             "Parameters\n----------\n"
             "list_of_str : list[str]\n\t\tOnly valid list[str] is "
             "acceptable.\n\n"
             "Examples\n--------\n"
             ">>> a = pylcs.TextsArray(['abcdefg', 'hijkl', 'mnop'])\n"
             ">>> a\n['abcdefg', 'hijkl', 'mnop']\n\n"
             ">>> b = pylcs.TextsArray(['qrstuv', 'wxyz'])\n"
             ">>> b\n['qrstuv', 'wxyz']\n\n",
             pybind11::arg("list_of_str"))
        .def_readonly("size", &TextsArray::size,
                      "Return an int representing number of texts.\n\n"
                      "See Also\n--------\n"
                      "int : Number of texts in the array.\n\n"
                      "Examples\n--------\n"
                      ">>> a = pylcs.TextsArray(['abcdefg', 'hijkl', 'mnop'])\n"
                      ">>> a.size\n3\n\n"
                      ">>> b = pylcs.TextsArray(['qrstuv', 'wxyz'])\n"
                      ">>> b.size\n2\n\n")
        .def("lengths", &TextsArray::get_lengths,
             "Return a list of int representing lengths of every text in the "
             "array.\n\n"
             "See Also\n--------\n"
             "list[int] : Lengths of every text in the array.\n\n"
             "Examples\n--------\n"
             ">>> a = pylcs.TextsArray(['abcdefg', 'hijkl', 'mnop'])\n"
             ">>> a.lengths()\n[7, 5, 4]\n\n"
             ">>> b = pylcs.TextsArray(['qrstuv', 'wxyz'])\n"
             ">>> b.lengths()\n[6, 4]\n\n")
        .def("texts", &TextsArray::get_texts,
             "Return a list of str representing texts array from 2D wchar_t "
             "pointer in C.\n\n"
             "See Also\n--------\n"
             "list[str] : Every text in the array.\n\n"
             "Examples\n--------\n"
             ">>> a = pylcs.TextsArray(['abcdefg', 'hijkl', 'mnop'])\n"
             ">>> a.texts()\n['abcdefg', 'hijkl', 'mnop']\n\n"
             ">>> b = pylcs.TextsArray(['qrstuv', 'wxyz'])\n"
             ">>> b.texts()\n['qrstuv', 'wxyz']\n\n")
        .def("__repr__", &TextsArray::__repr__,
             "Return a string representation for a particular TextsArray.\n\n"
             "See Also\n--------\n"
             "str : Respresentation for a particular TextsArray.\n\n"
             "Examples\n--------\n"
             ">>> a = pylcs.TextsArray(['abcdefg', 'hijkl', 'mnop'])\n"
             ">>> print(a)\n'['abcdefg', 'hijkl', 'mnop']'\n\n"
             ">>> b = pylcs.TextsArray(['qrstuv', 'wxyz'])\n"
             ">>> print(b)\n'['qrstuv', 'wxyz']'\n\n")
        .def("__getitem__", &TextsArray::__getitem__,
             "Return a string representing the text of the specific key in the "
             "array.\n\n"
             "See Also\n--------\n"
             "str : The text of specific key in the array.\n\n"
             "Examples\n--------\n"
             ">>> a = pylcs.TextsArray(['abcdefg', 'hijkl', 'mnop'])\n"
             ">>> a[2]\n'mnop'\n\n"
             ">>> b = pylcs.TextsArray(['qrstuv', 'wxyz'])\n"
             ">>> b[0]\n'qrstuv'\n\n",
             pybind11::arg("key"));
    m.def("drop_repeat",
          [](const std::vector<std::wstring> list_str, size_t threshold) {
              pybind11::scoped_ostream_redirect recout(
                  std::cout, pybind11::module::import("sys").attr("stdout"));
              pybind11::scoped_ostream_redirect recerr(
                  std::cerr, pybind11::module::import("sys").attr("stderr"));
              return drop_repeat(list_str, threshold);
          },
          "Return a TextsArray representing the result from dropping repeated "
          "for longest common "
          "substring.\n\n"
          "Parameters\n----------\n"
          "src : TextsArray object\n\tOnly valid TextsArray is acceptable.\n"
          "\tThat is input texts array to making dropping repeated.\n"
          "threshold: Int type\n\tOnly int is acceptable.\n"
          "\tThat is threshold determine minimux length of longest common "
          "substring.\n\n"
          "See Also\n--------\n"
          "TextsArray : The result from dropping repeated for longest common "
          "substring.\n\n"
          "Examples\n--------\n"
          ">>> a = pylcs.TextsArray(['longest longest', 'common common', 'sub "
          "string sub string'])\n"
          ">>> b = pylcs.drop_repeat(a, 5)\n"
          ">>> print(b)\n['longest ', 'common ', 'sub string ']\n\n",
          pybind11::arg("list_str"), pybind11::arg("threshold"));
    m.def("drop_repeat",
          [](const std::vector<std::wstring> list_str, size_t threshold,
             size_t batch_size) {
              pybind11::scoped_ostream_redirect recout(
                  std::cout, pybind11::module::import("sys").attr("stdout"));
              pybind11::scoped_ostream_redirect recerr(
                  std::cerr, pybind11::module::import("sys").attr("stderr"));
              return drop_repeat(list_str, threshold, batch_size);
          },
          "Return a TextsArray representing the result from dropping repeatd "
          "for longest common substring using batch in gpu.\n\n",
          pybind11::arg("list_str"), pybind11::arg("threshold"),
          pybind11::arg("batch_size"));
#ifdef VERSION_INFO
#define STRINGIFY(x) #x
#define MACRO_STR(x) STRINGIFY(x)
    m.attr("__version__") = MACRO_STR(VERSION_INFO);
#else
    m.attr("__version__") = "dev";
#endif
}
