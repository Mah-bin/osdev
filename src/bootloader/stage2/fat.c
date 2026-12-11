#include "fat.h"
#include "x86.h"

static uint8_t g_SectorBuf[512];
static uint8_t g_FatBuf[9 * 512];

static int read_lba(uint8_t drive, uint16_t lba, uint16_t spt, uint16_t heads,
                    uint16_t seg, uint16_t off)
{
    uint16_t temp = lba / spt;
    uint16_t sector = (lba % spt) + 1;
    uint16_t head = temp % heads;
    uint16_t cylinder = temp / heads;
    int retries;

    for (retries = 0; retries < 3; retries++) {
        if (x86_Disk_Read(drive, cylinder, sector, head, 1, seg, off))
            return 1;
    }
    return 0;
}

static int name_eq(const uint8_t* a, const char* b)
{
    int i;
    for (i = 0; i < 11; i++) {
        if (a[i] != (uint8_t)b[i])
            return 0;
    }
    return 1;
}

int fat_load_kernel(uint8_t drive, uint16_t destSegment)
{
    uint16_t ds = x86_GetDS();
    uint16_t bytesPerSector, reservedSectors, rootEntries, sectorsPerFat;
    uint16_t sectorsPerTrack, heads, rootDirSectors, cluster, nextVal;
    uint8_t sectorsPerCluster, fatCount;
    uint16_t rootDirLba, dataLba, fatIndex;
    uint16_t i, j, found = 0;

    /* 1. Read Boot Sector (LBA 0) to get FAT12 BPB values */
    if (!read_lba(drive, 0, 18, 2, ds, (uint16_t)g_SectorBuf))
        return 0;

    bytesPerSector    = *(uint16_t*)(g_SectorBuf + 11);
    sectorsPerCluster = g_SectorBuf[13];
    reservedSectors   = *(uint16_t*)(g_SectorBuf + 14);
    fatCount          = g_SectorBuf[16];
    rootEntries       = *(uint16_t*)(g_SectorBuf + 17);
    sectorsPerFat     = *(uint16_t*)(g_SectorBuf + 22);
    sectorsPerTrack   = *(uint16_t*)(g_SectorBuf + 24);
    heads             = *(uint16_t*)(g_SectorBuf + 26);

    rootDirLba     = reservedSectors + (uint16_t)fatCount * sectorsPerFat;
    rootDirSectors = (rootEntries * 32 + bytesPerSector - 1) / bytesPerSector;
    dataLba        = rootDirLba + rootDirSectors;

    /* 2. Search Root Directory for "KERNEL  BIN" */
    for (i = 0; i < rootDirSectors && !found; i++) {
        if (!read_lba(drive, rootDirLba + i, sectorsPerTrack, heads, ds, (uint16_t)g_SectorBuf))
            return 0;
        for (j = 0; j < 16; j++) {
            uint8_t* entry = g_SectorBuf + j * 32;
            if (name_eq(entry, "KERNEL  BIN")) {
                cluster = *(uint16_t*)(entry + 26);
                found = 1;
                break;
            }
        }
    }
    if (!found)
        return 0;

    /* 3. Load FAT table into g_FatBuf */
    for (i = 0; i < sectorsPerFat; i++) {
        if (!read_lba(drive, reservedSectors + i, sectorsPerTrack, heads,
                      ds, (uint16_t)(g_FatBuf + i * bytesPerSector)))
            return 0;
    }

    /* 4. Follow cluster chain and load kernel.bin to destSegment:0000 */
    while (cluster >= 2 && cluster < 0xFF8) {
        uint16_t lba = dataLba + (cluster - 2) * (uint16_t)sectorsPerCluster;
        for (i = 0; i < sectorsPerCluster; i++) {
            if (!read_lba(drive, lba + i, sectorsPerTrack, heads, destSegment, 0))
                return 0;
            destSegment += bytesPerSector >> 4;
        }

        fatIndex = cluster + (cluster >> 1);
        nextVal = *(uint16_t*)(g_FatBuf + fatIndex);
        cluster = (cluster & 1) ? (nextVal >> 4) : (nextVal & 0x0FFF);
    }

    return 1;
}
