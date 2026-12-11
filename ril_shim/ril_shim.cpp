#include <stddef.h>
#include <stdint.h>

extern "C" {
    int _ZN7android6Parcel13writeString16EPKDsj(void *self, const uint16_t *str, size_t len);

    int _ZN7android6Parcel13writeString16EPKtj(void *self, const uint16_t *str, size_t len) {
        return _ZN7android6Parcel13writeString16EPKDsj(self, str, len);
    }
}
