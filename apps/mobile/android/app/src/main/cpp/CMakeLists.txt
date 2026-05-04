cmake_minimum_required(VERSION 3.22.1)

project(ticket_manager_ocr)

add_library(
    ticket_manager_ocr
    SHARED
    paddle_ocr_jni.cpp
)

find_library(log-lib log)

target_link_libraries(
    ticket_manager_ocr
    ${log-lib}
)
