import 'dart:io';

import 'package:flutter/painting.dart';

ImageProvider<Object> avatarImage(String path) => FileImage(File(path));
