#include <stdio.h>
#include <string.h>
#include <iomanip>
#include <iostream>
#include <sstream>
#include "lcs.h"

__device__ void lcs_kernel_check_nan(TextsArray dst, int cudaIdx)
{
    size_t length = dst.lengths[cudaIdx];
    uint64_t front = 0;

    for (size_t i = 0; i < cudaIdx; i++) front += dst.lengths[i];

    if (dst.texts1d[front + 0] == L'n' && dst.texts1d[front + 1] == L'a' &&
        dst.texts1d[front + 2] == L'n' && dst.texts1d[front + 3] == L'\0')
    {
        for (size_t i = 0; i < length; i++) dst.texts1d[front + i] = L'\0';
    }
}

__device__ void lcs_kernel_reset_table(TextsArray dst, int *table, int cudaIdx)
{
    size_t length = dst.lengths[cudaIdx] + 1;
    uint64_t front_table = 0;

    for (int i = 0; i < cudaIdx; i++)
        front_table += (dst.lengths[i] + 1) * (dst.lengths[i] + 1);

    for (size_t i = 0; i < length; i++)
        for (size_t j = i; j < length; j++)
            table[front_table + i * length + j] = 0;
}

__device__ void lcs_kernel_get_repeat(TextsArray dst, int *table, int cudaIdx,
                                      size_t *max_length, size_t *max_idx)
{
    size_t length = dst.lengths[cudaIdx] + 1;
    uint64_t front = 0, front_table = 0;
    *max_length = 0;
    *max_idx = 0;

    for (int i = 0; i < cudaIdx; i++) front += dst.lengths[i];

    for (int i = 0; i < cudaIdx; i++)
        front_table += (dst.lengths[i] + 1) * (dst.lengths[i] + 1);

    for (size_t i = 1; i < length; i++)
    {
        for (size_t j = i + 1; j < length; j++)
        {
            if (dst.texts1d[front + i - 1] == dst.texts1d[front + j - 1] &&
                dst.texts1d[front + i - 1] != L'\0' &&
                table[front_table + (i - 1) * length + j - 1] < j - i)
            {
                table[front_table + i * length + j] =
                    table[front_table + (i - 1) * length + j - 1] + 1;
                if (table[front_table + i * length + j] > *max_length)
                {
                    *max_length = table[front_table + i * length + j];
                    *max_idx = *max_idx > i ? *max_idx : i;
                }
            }
            else
            {
                table[front_table + i * length + j] = 0;
            }
        }
    }
}

__device__ void lcs_kernel_get_rfind(TextsArray dst, int cudaIdx,
                                     size_t *max_length, size_t *max_idx)
{
    size_t length = dst.lengths[cudaIdx];
    size_t org_idx = *max_idx;
    uint64_t front = 0;

    if (max_length <= 0) return;
    for (int i = 0; i < cudaIdx; i++) front += dst.lengths[i];

    for (size_t i = length - *max_length; i >= *max_idx; i--)
    {
        bool found = true;
        for (size_t j = 0; j < *max_length; j++)
        {
            if (dst.texts1d[front + i + j] !=
                dst.texts1d[front + *max_idx - *max_length + j])
            {
                found = false;
                break;
            }
        }

        if (found)
        {
            *max_idx = i + *max_length;
            break;
        }
    }
    *max_length = (*max_idx == org_idx) ? 0 : *max_length;
    *max_idx = (*max_idx == org_idx) ? 0 : *max_idx;
}

__device__ void lcs_kernel_drop_repeat_once(TextsArray dst, int cudaIdx,
                                            size_t max_length, size_t max_idx)
{
    size_t length = dst.lengths[cudaIdx];
    uint64_t front = 0;

    if (max_length <= 0) return;
    for (int i = 0; i < cudaIdx; i++) front += dst.lengths[i];

    dst.texts1d[front + max_idx - max_length] = L' ';
    for (size_t i = max_idx - max_length; i < length; i++)
        if (max_length + i < length)
            dst.texts1d[front + i + 1] = dst.texts1d[front + max_length + i];

    for (size_t i = length - max_length + 1; i < length; i++)
        dst.texts1d[front + i] = L'\0';
}

__global__ void lcs_kernel_drop_repeat(TextsArray dst, int *table,
                                       size_t threshold)
{
    int idx = threadIdx.x + blockIdx.x * blockDim.x;
    if (idx >= dst.size) return;
    lcs_kernel_check_nan(dst, idx);
    while (true)
    {
        size_t sub_len = 0;
        size_t sub_idx = 0;
        uint64_t length = 0, table_size = 0;
        for (size_t i = 0; i < dst.size; i++) length += dst.lengths[i];
        for (size_t i = 0; i < dst.size; i++)
            table_size += (dst.lengths[i] + 1) * (dst.lengths[i] + 1);

        lcs_kernel_reset_table(dst, table, idx);
        lcs_kernel_get_repeat(dst, table, idx, &sub_len, &sub_idx);
        lcs_kernel_get_rfind(dst, idx, &sub_len, &sub_idx);
        if (sub_len < threshold) break;

        lcs_kernel_drop_repeat_once(dst, idx, sub_len, sub_idx);
        printf(
            "Idx: %d, block: %d, thread: %d, text_length: %lu, table_size: "
            "%lu, max_length: %ld, max_idx: %ld\n",
            idx, blockIdx.x, threadIdx.x, length, table_size, sub_len, sub_idx);
    }
}

void lcs_texts_to1d(TextsArray *dst)
{
    uint64_t total = 0;
    for (size_t i = 0; i < dst->size; i++) total += dst->lengths[i];

    if (dst->texts1d == nullptr || wcslen(dst->texts1d) != total + 1)
    {
        dst->texts1d = (wchar_t *)malloc((total + 1) * sizeof(wchar_t));
    }

    size_t idx = 0;
    for (size_t i = 0; i < dst->size; i++)
        for (size_t j = 0; j < dst->lengths[i]; j++)
            dst->texts1d[idx++] = dst->texts[i][j];
    dst->texts1d[-1] = wchar_t(NULL);
}

void lcs_texts_to2d(TextsArray *dst)
{
    uint64_t total = 0;
    for (size_t i = 0; i < dst->size; i++) total += dst->lengths[i];

    if (dst->texts == nullptr)
    {
        dst->texts = (wchar_t **)malloc(dst->size * sizeof(wchar_t *));
        for (size_t i = 0; i < dst->size; i++)
            dst->texts[i] =
                (wchar_t *)malloc((dst->lengths[i] + 1) * sizeof(wchar_t));
    }

    int idx = 0;
    for (size_t i = 0; i < dst->size; i++)
    {
        for (size_t j = 0; j < dst->lengths[i]; j++)
            dst->texts[i][j] = dst->texts1d[idx++];
        dst->texts[i][dst->lengths[i]] = L'\0';
        dst->lengths[i] = wcslen(dst->texts[i]);
    }
}

void lcs_gmalloc_table(int **table, size_t size, size_t *lengths)
{
    cudaError_t cudaStatus;
    uint64_t total = 0;
    for (size_t i = 0; i < size; i++)
        total += (lengths[i] + 1) * (lengths[i] + 1);

    cudaStatus = cudaMalloc((void **)&(*table), total * sizeof(int));
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string("Allocate array failed (longest common substring).\n") +
            cuda_get_alloc_error(cudaStatus, total * sizeof(int));
        throw std::runtime_error(error.c_str());
    }
}

void lcs_gmalloc_texts(TextsArray *dst, size_t size, size_t *lengths)
{
    cudaError_t cudaStatus;
    uint64_t total = 0;
    for (size_t i = 0; i < size; i++) total += lengths[i];

    cudaStatus = cudaMalloc((void **)&dst->lengths, size * sizeof(size_t));
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string("Allocate array failed (TextsArray length).\n") +
            cuda_get_alloc_error(cudaStatus, size * sizeof(size_t));
        throw std::runtime_error(error.c_str());
    }

    cudaStatus =
        cudaMalloc((void **)&dst->texts1d, (total + 1) * sizeof(wchar_t));
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string("Allocate array failed (TextsArray).\n") +
            cuda_get_alloc_error(cudaStatus, (total + 1) * sizeof(wchar_t));
        throw std::runtime_error(error.c_str());
    }
}

void lcs_gmemcpy_texts(TextsArray *host, TextsArray *device)
{
    cudaError_t cudaStatus;
    uint64_t total = 0;
    for (size_t i = 0; i < host->size; i++) total += host->lengths[i];

    lcs_texts_to1d(host);
    device->size = host->size;
    cudaStatus =
        cudaMemcpy(device->lengths, host->lengths,
                   device->size * sizeof(size_t), cudaMemcpyHostToDevice);
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string(
                "CUDA memory copy from host to device failed (TextsArray "
                "lengths).\n") +
            CUDA_ERROR(cudaStatus);
        throw std::runtime_error(error.c_str());
    }

    cudaStatus =
        cudaMemcpy(device->texts1d, host->texts1d,
                   (total + 1) * sizeof(wchar_t), cudaMemcpyHostToDevice);
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string(
                "CUDA memory copy from host to device failed (TextsArray).\n") +
            CUDA_ERROR(cudaStatus);
        throw std::runtime_error(error.c_str());
    }
}

void lcs_hmemcpy_texts(TextsArray *device, TextsArray *host)
{
    cudaError_t cudaStatus;
    uint64_t total = 0;

    host->lengths = (size_t *)malloc(device->size * sizeof(size_t));

    host->size = device->size;
    cudaStatus =
        cudaMemcpy(host->lengths, device->lengths,
                   device->size * sizeof(size_t), cudaMemcpyDeviceToHost);
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string(
                "CUDA memory copy from device to host failed (TextsArray "
                "lengths).\n") +
            CUDA_ERROR(cudaStatus);
        throw std::runtime_error(error.c_str());
    }

    for (size_t i = 0; i < host->size; i++) total += host->lengths[i];
    host->texts1d = (wchar_t *)malloc((total + 1) * sizeof(wchar_t));

    cudaStatus =
        cudaMemcpy(host->texts1d, device->texts1d,
                   (total + 1) * sizeof(wchar_t), cudaMemcpyDeviceToHost);
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string(
                "CUDA memory copy from device to host failed (TextsArray).\n") +
            CUDA_ERROR(cudaStatus);
        throw std::runtime_error(error.c_str());
    }
}

void lcs_gfree_texts(TextsArray *dst)
{
    cudaError_t cudaStatus;

    cudaStatus = cudaFree(dst->lengths);
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string(
                "CUDA memory free array failed (TextsArray length).\n") +
            CUDA_ERROR(cudaStatus);
        throw std::runtime_error(error.c_str());
    }

    cudaStatus = cudaFree(dst->texts1d);
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string("CUDA memory free array failed (TextsArray).\n") +
            CUDA_ERROR(cudaStatus);
        throw std::runtime_error(error.c_str());
    }
}

void lcs_gfree_table(int **table)
{
    cudaError_t cudaStatus;

    cudaStatus = cudaFree(*table);
    if (cudaStatus != cudaSuccess)
    {
        std::string error =
            std::string(
                "CUDA memory free array failed (longest common substring).\n") +
            CUDA_ERROR(cudaStatus);
        throw std::runtime_error(error.c_str());
    }
}

void lcs_hmalloc_texts(TextsArray *dst, size_t size, size_t *lengths)
{
    dst->texts = (wchar_t **)malloc(size * sizeof(wchar_t *));
    dst->lengths = (size_t *)malloc(size * sizeof(size_t *));
    dst->size = size;

    for (size_t i = 0; i < dst->size; i++)
    {
        dst->texts[i] = (wchar_t *)malloc(lengths[i] * sizeof(wchar_t));
        dst->lengths[i] = lengths[i];
    }
}

void lcs_texts_clone(TextsArray src, TextsArray *dst)
{
    for (size_t i = 0; i < dst->size; i++)
        for (size_t j = 0; j < dst->lengths[i]; j++)
            dst->texts[i][j] = src.texts[i][j];

    lcs_texts_to1d(dst);
}

TextsArray *drop_repeat_ptr(TextsArray src, size_t threshold)
{
    size_t thread = (src.size >= 1024) ? 1024 : src.size;
    size_t block =
        (src.size % thread > 0) ? src.size / thread + 1 : src.size / thread;
    dim3 thread_per_block(thread);
    dim3 block_per_grid(block);
    TextsArray *dst = (TextsArray *)malloc(sizeof(TextsArray));
    TextsArray dst_gpu;
    int *table;

    std::cout << "Size: " << src.size << ", threshold: " << threshold
              << std::endl;
    std::cout << "BlockDim: " << block << ", ThreadDim: " << thread
              << std::endl;
    lcs_gmalloc_texts(&dst_gpu, src.size, src.lengths);
    lcs_gmemcpy_texts(&src, &dst_gpu);
    lcs_gmalloc_table(&table, src.size, src.lengths);

    lcs_kernel_drop_repeat<<<block_per_grid, thread_per_block>>>(dst_gpu, table,
                                                                 threshold);

    lcs_hmemcpy_texts(&dst_gpu, dst);
    lcs_texts_to2d(dst);
    lcs_gfree_texts(&dst_gpu);
    lcs_gfree_table(&table);
    cudaDeviceReset();
    return dst;
}

TextsArray *drop_repeat_ptr(TextsArray src, size_t threshold, size_t batch_size)
{
    TextsArray *dst = (TextsArray *)malloc(sizeof(TextsArray));
    if (batch_size <= 0)
        std::runtime_error("Invalid batch size <= 0");
    else if (batch_size == 1)
    {
        dst = drop_repeat_ptr(src, threshold);
        return dst;
    }

    size_t num_batch = src.size / batch_size + 1;
    lcs_hmalloc_texts(dst, src.size, src.lengths);
    lcs_texts_clone(src, dst);

    for (size_t i = 0; i < num_batch; i++)
    {
        size_t start = i * batch_size;
        size_t end = ((i + 1) * batch_size < src.size) ? start + batch_size - 1
                                                       : src.size - 1;
        if (start >= src.size) break;

        std::cout << "Batch #: " << std::setw(5) << i + 1 << " / "
                  << std::setw(5) << num_batch
                  << ", global ID: " << std::setw(8) << start << " -> "
                  << std::setw(8) << end << std::endl;

        TextsArray *mini_batch = (TextsArray *)malloc(sizeof(TextsArray));
        TextsArray *mini_batch_dst = (TextsArray *)malloc(sizeof(TextsArray));
        lcs_hmalloc_texts(mini_batch, end - start + 1, &src.lengths[start]);

        for (size_t r = 0; r < mini_batch->size; r++)
            for (size_t c = 0; c < mini_batch->lengths[r]; c++)
                mini_batch->texts[r][c] = dst->texts[start + r][c];

        mini_batch_dst = drop_repeat_ptr(*mini_batch, threshold);

        for (size_t r = 0; r < mini_batch->size; r++)
            for (size_t c = 0; c < mini_batch->lengths[r]; c++)
                dst->texts[start + r][c] = mini_batch_dst->texts[r][c];
    }

    return dst;
}
