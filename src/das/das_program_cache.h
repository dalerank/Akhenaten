#pragma once

#include "daScript/daScript.h"
#include "daScript/ast/ast_serializer.h"

#include "core/bstring.h"

#include <filesystem>
#include <memory>
#include <string>

class das_program_cache {
public:
    das::ModuleCacheStream open(pcstr script);
    void close();
    static void release_files() { file_infos.clear(); }

    const std::string& summary() const { return state; }

private:
    struct header_t {
        uint64_t build = 0;
        uint64_t size = 0;
        uint64_t checksum = 0;
    };

    static uint64_t build_id();
    bool read_file();
    bool write_file();

    std::filesystem::path file;
    das::SerializationStorageVector stored;
    das::SerializationStorageVector fresh;
    std::unique_ptr<das::AstSerializer> reader;
    std::unique_ptr<das::AstSerializer> writer;
    static inline das::vector<das::FileInfoPtr> file_infos;
    std::string state = "not used";
};
