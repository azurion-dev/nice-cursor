package cursor;

import cursor.config.CursorConfig;
import openfl.display.BitmapData;

/**
 * Dados internos de cache + config de um cursor.
 */
typedef CursorData =
{
	var cache:Null<BitmapData>;
	var config:CursorConfig;
	var set:(BitmapData) -> Void;
}
