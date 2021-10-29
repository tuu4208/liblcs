#ifndef __SPP_H__
#define __SPP_H__

#include <cuda_runtime.h>
#include <device_launch_parameters.h>
#include <string>
#include <vector>

#define PYBIND11_MODULE_NAME pylcs

typedef struct TextsArray_t
{
    TextsArray_t() {}
    TextsArray_t(const std::vector<std::wstring> &list_str);
    std::vector<std::wstring> get_texts();
    std::vector<size_t> get_lengths();
    std::wstring __repr__();
    std::wstring __getitem__(size_t key);
    size_t size;
    wchar_t **texts = nullptr;
    size_t *lengths = nullptr;
    wchar_t *texts1d = nullptr;
} TextsArray;

const std::vector<std::wstring> &drop_repeat(
    const std::vector<std::wstring> &list_str, size_t threshold);
const std::vector<std::wstring> &drop_repeat(
    const std::vector<std::wstring> &list_str, size_t threshold,
    size_t batch_size);
TextsArray *drop_repeat_ptr(TextsArray src, size_t threshold);
TextsArray *drop_repeat_ptr(TextsArray src, size_t threshold,
                            size_t batch_size);
std::string cuda_get_alloc_error(cudaError_t cudaStatus, uint64_t size);
std::string CUDA_ERROR(cudaError_t cudaStatus);

void lcs_texts_to1d(TextsArray *dst);
void lcs_texts_to2d(TextsArray *dst);
void lcs_texts_clone(TextsArray src, TextsArray *dst);
void lcs_gmalloc_texts(TextsArray *dst, size_t size, size_t *lengths);
void lcs_gmalloc_table(int **table, size_t size, size_t *lengths);
void lcs_hmalloc_texts(TextsArray *dst, size_t size, size_t *lengths);
void lcs_gmemcpy_texts(TextsArray *host, TextsArray *device);
void lcs_hmemcpy_texts(TextsArray *device, TextsArray *host);
void lcs_gfree_texts(TextsArray *dst);
void lcs_gfree_table(int **table);

__device__ void lcs_kernel_check_nan(TextsArray dst, int cudaIdx);
__device__ void lcs_kernel_reset_table(TextsArray dst, int *table, int cudaIdx);
__device__ void lcs_kernel_get_repeat(TextsArray dst, int *table, int cudaIdx,
                                      size_t *max_length, size_t *max_idx);
__device__ void lcs_kernel_get_rfind(TextsArray dst, int cudaIdx,
                                     size_t *max_length, size_t *max_idx);
__device__ void lcs_kernel_drop_repeat_once(TextsArray dst, int cudaIdx,
                                            size_t max_length, size_t max_idx);
__global__ void lcs_kernel_drop_repeat(TextsArray dst, int *table,
                                       size_t threshold);

#endif
