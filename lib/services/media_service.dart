import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum ResultadoPermissaoMidia { concedida, negada, negadaPermanentemente }

class ResultadoCapturaFoto {
  final ResultadoPermissaoMidia permissao;
  final String? caminhoArquivo;

  const ResultadoCapturaFoto({required this.permissao, this.caminhoArquivo});
}

class MediaService {
  final ImagePicker _picker;

  MediaService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  Future<ResultadoCapturaFoto> tirarFotoCamera() async {
    final status = await Permission.camera.request();

    if (status.isPermanentlyDenied) {
      return const ResultadoCapturaFoto(
        permissao: ResultadoPermissaoMidia.negadaPermanentemente,
      );
    }

    if (!status.isGranted) {
      return const ResultadoCapturaFoto(
        permissao: ResultadoPermissaoMidia.negada,
      );
    }

    final arquivo = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
    );

    return ResultadoCapturaFoto(
      permissao: ResultadoPermissaoMidia.concedida,
      caminhoArquivo: arquivo?.path,
    );
  }

  Future<String?> escolherDaGaleria() async {
    final arquivo = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );
    return arquivo?.path;
  }

  Future<void> abrirConfiguracoes() async {
    await openAppSettings();
  }
}
