import 'package:drift/drift.dart';
import 'connection_stub.dart'
    if (dart.library.ffi) 'connection_native.dart'
    if (dart.library.js_interop) 'connection_web.dart'
    if (dart.library.html) 'connection_web.dart';

QueryExecutor openConnectionImpl() => openConnection();
