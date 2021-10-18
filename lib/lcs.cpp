#include "lcs.h"

TextsArray::TextsArray_t(const std::vector<std::wstring> &list_str)
{
    size = list_str.size();

    texts = (wchar_t **)malloc(size * sizeof(wchar_t *));
    lengths = (size_t *)malloc(size * sizeof(size_t *));
    for (size_t i = 0; i < size; i++)
    {
        texts[i] = (wchar_t *)malloc(list_str[i].length() * sizeof(wchar_t));
        lengths[i] = list_str[i].length();

        for (size_t j = 0; j < lengths[i]; j++)
        {
            texts[i][j] = list_str[i].c_str()[j];
        }
    }
}

std::vector<std::wstring> TextsArray::get_texts()
{
    std::vector<std::wstring> ret;

    for (size_t i = 0; i < size; i++)
    {
        std::wstring tmp;
        for (size_t j = 0; j < lengths[i]; j++)
            if (texts[i][j] != wchar_t(NULL)) tmp += texts[i][j];
        ret.push_back(tmp);
    }
    return ret;
}

std::vector<size_t> TextsArray::get_lengths()
{
    std::vector<size_t> ret;
    for (size_t i = 0; i < size; i++)
    {
        ret.push_back(lengths[i]);
    }
    return ret;
}

std::wstring TextsArray::__repr__()
{
    std::wstring ret;
    std::vector<std::wstring> texts = get_texts();

    ret = L"[";
    for (size_t i = 0; i < texts.size(); i++)
        ret += (i < texts.size() - 1) ? texts[i] + L", " : texts[i] + L"]";

    return ret;
}

std::wstring TextsArray::__getitem__(size_t key) { return get_texts()[key]; }

TextsArray &drop_repeat(TextsArray src, size_t threshold)
{
    TextsArray *dst = drop_repeat_ptr(src, threshold);
    return *dst;
}
TextsArray &drop_repeat_batch(TextsArray src, size_t threshold,
                              size_t batch_size)
{
    TextsArray *dst = drop_repeat_batch_ptr(src, threshold, batch_size);
    return *dst;
}
