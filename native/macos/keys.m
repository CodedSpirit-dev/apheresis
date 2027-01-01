// Saves the keys of the AI services in the keychain of macOS.
#import "apheresis_mac.h"
#import <Security/Security.h>

static NSMutableDictionary *item_of(const uint8_t *name, uint64_t len) {
    NSString *service = [[NSString alloc] initWithBytes:name length:len encoding:NSUTF8StringEncoding];
    return [@{
        (id)kSecClass: (id)kSecClassGenericPassword,
        (id)kSecAttrService: @"Apheresis",
        (id)kSecAttrAccount: service ?: @"",
    } mutableCopy];
}

// Saves a key, or deletes it if the new key is empty. Returns 1 when it is complete.
int32_t apheresis_key_save(const uint8_t *name, uint64_t name_len, const uint8_t *key, uint64_t len) {
    @autoreleasepool {
        NSMutableDictionary *item = item_of(name, name_len);
        OSStatus gone = SecItemDelete((__bridge CFDictionaryRef)item);
        if (len == 0) return gone == errSecSuccess || gone == errSecItemNotFound;
        item[(id)kSecValueData] = [NSData dataWithBytes:key length:len];
        return SecItemAdd((__bridge CFDictionaryRef)item, NULL) == errSecSuccess;
    }
}

// Writes a saved key to `out` and returns its length. Returns 0 if there is no key.
int32_t apheresis_key_read(const uint8_t *name, uint64_t name_len, uint8_t *out, uint64_t cap) {
    @autoreleasepool {
        NSMutableDictionary *item = item_of(name, name_len);
        item[(id)kSecReturnData] = @YES;
        CFTypeRef found = NULL;
        if (SecItemCopyMatching((__bridge CFDictionaryRef)item, &found) != errSecSuccess) return 0;
        NSData *key = CFBridgingRelease(found);
        if (key.length > cap) return 0;
        memcpy(out, key.bytes, key.length);
        return (int32_t)key.length;
    }
}
