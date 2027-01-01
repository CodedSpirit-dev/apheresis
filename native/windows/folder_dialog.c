// The folder dialog of the system. Writes the UTF-8 path to `out` and returns its length. Returns 0 if the user
// canceled the dialog. Returns -1 if the dialog did not open or the path does not fit.
#include <stddef.h>
#include <stdint.h>

#ifdef _WIN32
#define COBJMACROS
#include <windows.h>
#include <shobjidl.h>

int32_t apheresis_choose_folder(uint8_t *out, size_t cap) {
    HRESULT init = CoInitializeEx(NULL, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    IFileOpenDialog *dialog = NULL;
    IShellItem *item = NULL;
    PWSTR path = NULL;
    int32_t result = -1;
    HRESULT hr = CoCreateInstance(&CLSID_FileOpenDialog, NULL, CLSCTX_INPROC_SERVER, &IID_IFileOpenDialog, (void **)&dialog);
    if (FAILED(hr)) goto done;
    DWORD options = 0;
    IFileOpenDialog_GetOptions(dialog, &options);
    IFileOpenDialog_SetOptions(dialog, options | FOS_PICKFOLDERS | FOS_FORCEFILESYSTEM | FOS_PATHMUSTEXIST);
    hr = IFileOpenDialog_Show(dialog, GetActiveWindow());
    if (hr == HRESULT_FROM_WIN32(ERROR_CANCELLED)) { result = 0; goto done; }
    if (FAILED(hr)) goto done;
    if (FAILED(IFileOpenDialog_GetResult(dialog, &item))) goto done;
    if (FAILED(IShellItem_GetDisplayName(item, SIGDN_FILESYSPATH, &path))) goto done;
    int n = WideCharToMultiByte(CP_UTF8, WC_ERR_INVALID_CHARS, path, -1, NULL, 0, NULL, NULL);
    if (n > 1 && (size_t)n <= cap && WideCharToMultiByte(CP_UTF8, WC_ERR_INVALID_CHARS, path, -1, (char *)out, n, NULL, NULL) == n) result = n - 1;
done:
    if (path) CoTaskMemFree(path);
    if (item) IShellItem_Release(item);
    if (dialog) IFileOpenDialog_Release(dialog);
    if (SUCCEEDED(init)) CoUninitialize();
    return result;
}
#elif !defined(__APPLE__)
int32_t apheresis_choose_folder(uint8_t *out, size_t cap) { (void)out; (void)cap; return -1; }
#endif