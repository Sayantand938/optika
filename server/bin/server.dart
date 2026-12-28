import 'dart:io';

import 'package:server/src/config.dart';
import 'package:server/src/handlers/consultant_handlers.dart';
import 'package:server/src/handlers/customer_handlers.dart';
import 'package:server/src/handlers/dropdown_option_handlers.dart';
import 'package:server/src/handlers/frame_handlers.dart';
import 'package:server/src/handlers/helpers.dart';
import 'package:server/src/handlers/lens_handlers.dart';
import 'package:server/src/handlers/order_handlers.dart';
import 'package:server/src/repositories/supabase_consultant_repository.dart';
import 'package:server/src/repositories/supabase_customer_repository.dart';
import 'package:server/src/repositories/supabase_dropdown_option_repository.dart';
import 'package:server/src/repositories/supabase_frame_repository.dart';
import 'package:server/src/repositories/supabase_lens_repository.dart';
import 'package:server/src/repositories/supabase_order_repository.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';
import 'package:supabase/supabase.dart';

void main(List<String> args) async {
  final config = AppConfig.load();
  final supabase =
      SupabaseClient(config.supabaseUrl, config.supabaseServiceRoleKey);

  final dropdownRepo = SupabaseDropdownOptionRepository(supabase);
  final customerRepo = SupabaseCustomerRepository(supabase, dropdownRepo);
  final consultantRepo = SupabaseConsultantRepository(supabase, dropdownRepo);
  final frameRepo = SupabaseFrameRepository(supabase, dropdownRepo);
  final lensRepo = SupabaseLensRepository(supabase, dropdownRepo);

  final customerHandlers = CustomerHandlers(customerRepo);
  final consultantHandlers = ConsultantHandlers(consultantRepo);
  final frameHandlers = FrameHandlers(frameRepo);
  final lensHandlers = LensHandlers(lensRepo);
  final dropdownHandlers = DropdownOptionHandlers(dropdownRepo);
  final orderHandlers = OrderHandlers(
    SupabaseOrderRepository(supabase, dropdownRepo),
    frameRepo,
    lensRepo,
  );

  final router = Router()
    ..get('/api/v1/health', (_) => dataResponse({'status': 'ok'}))
    ..get('/api/v1/customers', customerHandlers.list)
    ..get('/api/v1/customers/<id>', customerHandlers.getById)
    ..post('/api/v1/customers', customerHandlers.create)
    ..put('/api/v1/customers/<id>', customerHandlers.update)
    ..delete('/api/v1/customers/<id>', customerHandlers.delete)
    ..get('/api/v1/consultants', consultantHandlers.list)
    ..get('/api/v1/consultants/<id>', consultantHandlers.getById)
    ..post('/api/v1/consultants', consultantHandlers.create)
    ..put('/api/v1/consultants/<id>', consultantHandlers.update)
    ..delete('/api/v1/consultants/<id>', consultantHandlers.delete)
    ..get('/api/v1/frames', frameHandlers.list)
    ..get('/api/v1/frames/<id>', frameHandlers.getById)
    ..post('/api/v1/frames', frameHandlers.create)
    ..put('/api/v1/frames/<id>', frameHandlers.update)
    ..delete('/api/v1/frames/<id>', frameHandlers.delete)
    ..get('/api/v1/lenses', lensHandlers.list)
    ..get('/api/v1/lenses/<id>', lensHandlers.getById)
    ..post('/api/v1/lenses', lensHandlers.create)
    ..put('/api/v1/lenses/<id>', lensHandlers.update)
    ..delete('/api/v1/lenses/<id>', lensHandlers.delete)
    ..get('/api/v1/dropdown-options', dropdownHandlers.list)
    ..post('/api/v1/dropdown-options', dropdownHandlers.add)
    ..patch('/api/v1/dropdown-options/<key>', dropdownHandlers.rename)
    ..get('/api/v1/dropdown-options/<key>/usage', dropdownHandlers.usage)
    ..delete('/api/v1/dropdown-options/<key>', dropdownHandlers.delete)
    ..get('/api/v1/orders/next-seq', orderHandlers.nextSeq)
    ..get('/api/v1/orders', orderHandlers.list)
    ..get('/api/v1/orders/<id>', orderHandlers.getById)
    ..post('/api/v1/orders', orderHandlers.create)
    ..patch('/api/v1/orders/<id>', orderHandlers.updateDetails)
    ..post('/api/v1/orders/<id>/items', orderHandlers.addItem)
    ..patch('/api/v1/orders/<id>/items/<itemId>', orderHandlers.setItemQuantity)
    ..delete('/api/v1/orders/<id>/items/<itemId>', orderHandlers.removeItem)
    ..patch('/api/v1/orders/<id>/billing', orderHandlers.updateBilling)
    ..post('/api/v1/orders/<id>/confirm', orderHandlers.confirm)
    ..delete('/api/v1/orders/<id>', orderHandlers.delete);

  // Serve the React build output from web/dist.
  final webDistPath = Platform.environment['WEB_DIST'] ?? '../web/dist';
  final staticHandler = createStaticHandler(
    webDistPath,
    defaultDocument: 'index.html',
    serveFilesOutsidePath: true,
  );

  final handler = Pipeline()
      .addMiddleware(logRequests())
      .addHandler((request) {
        if (request.url.path.startsWith('api/')) {
          return router.call(request);
        }
        return staticHandler(request);
      });

  final server = await serve(handler, InternetAddress.anyIPv4, config.port);
  print('Server listening on port ${server.port}');
  print('Supabase: ${config.supabaseUrl}');
  print('Serving React app from: $webDistPath');
}
