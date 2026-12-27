package com.example.jim_bro

import androidx.core.content.FileProvider

/** Shares a downloaded update. Using FileProvider directly crashes on some devices. */
class UpdateFiles : FileProvider(R.xml.update_paths)
