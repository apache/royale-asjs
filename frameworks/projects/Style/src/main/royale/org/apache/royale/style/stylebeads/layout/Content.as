////////////////////////////////////////////////////////////////////////////////
//
//  Licensed to the Apache Software Foundation (ASF) under one or more
//  contributor license agreements.  See the NOTICE file distributed with
//  this work for additional information regarding copyright ownership.
//  The ASF licenses this file to You under the Apache License, Version 2.0
//  (the "License"); you may not use this file except in compliance with
//  the License.  You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//
////////////////////////////////////////////////////////////////////////////////
package org.apache.royale.style.stylebeads.layout
{
	import org.apache.royale.debugging.assert;
	import org.apache.royale.style.stylebeads.LeafStyleBase;

	/**
	 * Sets the CSS content property. Supply CSS values, including quotes around
	 * literal text, or a registered CSSLookup name.
	 */
	public class Content extends LeafStyleBase
	{
		/**
		 * @param value A CSS content value. Defaults to an empty CSS string.
		 */
		public function Content(value:* = '""')
		{
			super("content-css", "content", value);
		}

		override public function set value(value:*):void
		{
			assert(value is String && value.length > 0, "Content requires a non-empty CSS value");
			_value = value;
			calculatedRuleValue = acceptVar(value);

			// Preserve every UTF-16 code unit so different CSS values cannot share a class.
			var selector:String = "";
			for (var i:int = 0; i < value.length; i++)
				selector += ("0000" + value.charCodeAt(i).toString(16)).slice(-4);
			calculatedSelector = selector;
		}
	}
}
