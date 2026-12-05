package cursor.config;

import flixel.util.FlxColor;

/**
 * Configurações padrão dos cursores.
 *
 * PARA TROCAR AS IMAGENS:
 * 1. Substitua os PNGs em: assets/images/cursor/
 *    (default.png, pointer.png, grabbing.png, cross.png, text-field.png, loading.png)
 * 2. Ou altere o campo `graphic` de cada config abaixo para o caminho da sua imagem.
 *
 * Você também pode criar configs extras e usá-las com Cursor.setCustomConfig()
 * ou Cursor.loadCustom().
 */
@:keep
final class CursorConstants
{
	/** Cursor padrão (seta). */
	public static var CURSOR_DEFAULT_CONFIG:CursorConfig =
		{
			graphic: '$IMAGES_PATH/cursor/default.png',
			color: FlxColor.WHITE
		};

	/** Cursor pointer (mãozinha / clique). */
	public static var CURSOR_POINTER_CONFIG:CursorConfig =
		{
			graphic: '$IMAGES_PATH/cursor/pointer.png',
			color: 0xFF429654
		};

	/** Cursor grab (arrastar). */
	public static var CURSOR_GRAB_CONFIG:CursorConfig =
		{
			graphic: '$IMAGES_PATH/cursor/grabbing.png',
			color: 0xFF429654,
			yOffset: -5
		};

	/** Cursor crosshair. */
	public static var CURSOR_CROSS_CONFIG:CursorConfig =
		{
			graphic: '$IMAGES_PATH/cursor/cross.png',
			color: FlxColor.WHITE,
			xOffset: -3,
			yOffset: -3
		};

	/** Cursor de texto. */
	public static var CURSOR_TEXT_CONFIG:CursorConfig =
		{
			graphic: '$IMAGES_PATH/cursor/text-field.png',
			color: FlxColor.GRAY
		};

	/** Cursor de loading. */
	public static var CURSOR_LOADING_CONFIG:CursorConfig =
		{
			graphic: '$IMAGES_PATH/cursor/loading.png',
			color: FlxColor.BLUE,
			xOffset: -3,
			yOffset: -3
		};

	// ---------------------------------------------------------------------------
	// Paths da lib (não precisa mexer normalmente)
	// ---------------------------------------------------------------------------

	public static inline var LIB_NAME:String = 'nice-cursor';
	public static inline var ASSETS_PATH:String = 'assets/$LIB_NAME';
	public static inline var IMAGES_PATH:String = '$ASSETS_PATH/images';
}
