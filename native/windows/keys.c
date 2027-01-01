// Saves the keys of the AI services in the Credential Manager of Windows.
#include <stddef.h>
#include <stdint.h>

#ifdef _WIN32
#include <windows.h>
#include <wincred.h>

enum { NAME_ROOM = 128 };

// Writes `Apheresis/name` in UTF-16. Returns 0 if it does not fit.
static int target_of(const uint8_t *name, uint64_t len, wchar_t out[NAME_ROOM]) {
    static const wchar_t before[] = L"Apheresis/";
    int start = (int)(sizeof(before) / sizeof(before[0])) - 1;
    for (int i = 0; i < start; i++) out[i] = before[i];
    int n = len > 0 && len < NAME_ROOM ? MultiByteToWideChar(CP_UTF8, 0, (const char *)name, (int)len, out + start, NAME_ROOM - start - 1) : 0;
    out[start + n] = 0;
    return n;
}

// Saves a key, or deletes it if the new key is empty. Returns 1 when it is complete.
int32_t apheresis_key_save(const uint8_t *name, uint64_t name_len, const uint8_t *key, uint64_t len) {
    wchar_t target[NAME_ROOM];
    if (!target_of(name, name_len, target) || len > CRED_MAX_CREDENTIAL_BLOB_SIZE) return 0;
    if (len == 0) return CredDeleteW(target, CRED_TYPE_GENERIC, 0) || GetLastError() == ERROR_NOT_FOUND;
    CREDENTIALW c = {
        .Type = CRED_TYPE_GENERIC, .TargetName = target, .UserName = L"Apheresis", .Persist = CRED_PERSIST_LOCAL_MACHINE,
        .CredentialBlob = (LPBYTE)key, .CredentialBlobSize = (DWORD)len,
    };
    return CredWriteW(&c, 0) != 0;
}

// Writes a saved key to `out` and returns its length. Returns 0 if there is no key.
int32_t apheresis_key_read(const uint8_t *name, uint64_t name_len, uint8_t *out, uint64_t cap) {
    wchar_t target[NAME_ROOM];
    PCREDENTIALW c = NULL;
    int32_t n = 0;
    if (!target_of(name, name_len, target) || !CredReadW(target, CRED_TYPE_GENERIC, 0, &c)) return 0;
    if (c->CredentialBlobSize <= cap) {
        n = (int32_t)c->CredentialBlobSize;
        memcpy(out, c->CredentialBlob, c->CredentialBlobSize);
    }
    SecureZeroMemory(c->CredentialBlob, c->CredentialBlobSize);
    CredFree(c);
    return n;
}
#endif
