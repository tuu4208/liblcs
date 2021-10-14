#include "lcs.h"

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
