package cursor.config;

import flixel.util.FlxColor;
import flixel.system.FlxAssets.FlxGraphicAsset;

/**
 * Define a imagem e as configurações de exibição de um cursor.
 *
 * - graphic: caminho da imagem (obrigatório)
 * - color:  tint (opcional, default branco)
 * - scale:  escala (opcional, default 1)
 * - xOffset / yOffset: hotspot (opcional, default 0)
 */
typedef CursorConfig =
{
	/** Caminho da imagem do cursor. */
	var graphic:String;

	/** Cor de tint. Se omitido/null = branco. */
	@:optional var color:Null<FlxColor>;

	/** Escala. Se omitido/null = 1. */
	@:optional var scale:Null<Float>;

	/** Offset horizontal do hotspot. */
	@:optional var xOffset:Null<Int>;

	/** Offset vertical do hotspot. */
	@:optional var yOffset:Null<Int>;
}
