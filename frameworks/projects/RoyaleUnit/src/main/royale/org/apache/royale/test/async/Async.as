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
package org.apache.royale.test.async
{
	import org.apache.royale.events.Event;
	import org.apache.royale.events.EventDispatcher;
	import org.apache.royale.test.Assert;

	/**
	 * Helper functions for tests marked with <code>[Test(async)]</code> metadata.
	 */
	public class Async
	{
		/**
		 * Returns a callback that completes an asynchronous test before its
		 * timeout. Call it with no arguments on success, or with an Error on
		 * failure. Existing delayed checks must also finish before the test
		 * completes. If the callback is never called, the test times out.
		 *
		 * Only the first call is used. Catch errors in asynchronous callbacks
		 * and pass them to the completion callback.
		 *
		 * <pre>
		 * [Test(async,timeout="1000")]
		 * public function testOperation():void
		 * {
		 *     var done:(error?:Error)=>void = Async.createCompletion(this);
		 *     operation(function():void {
		 *         try {
		 *             Assert.assertTrue(operationSucceeded());
		 *             done();
		 *         } catch(error:Error) {
		 *             done(error);
		 *         }
		 *     });
		 * }
		 * </pre>
		 */
		public static function createCompletion(testCase:Object):(error?:Error)=>void
		{
			var handler:IAsyncCompletionHandler = AsyncLocator.getAsyncHandlerForTest(testCase) as IAsyncCompletionHandler;
			if(!handler)
			{
				throw new Error("The current test runner does not support explicit async completion.");
			}
			return handler.createCompletion();
		}

		/**
		 * Calls a function after a delay, measured in milliseconds.
		 */
		public static function delayCall(testCase:Object, delayedFunction:Function, delayMS:int):void
		{
			var handler:IAsyncHandler = AsyncLocator.getAsyncHandlerForTest(testCase);
			handler.asyncHandler(function():void
			{
				delayedFunction();
			}, delayMS);
		}
		
		/**
		 * If an event is not dispatched within the specified delay (measured in
		 * milliseconds), the test will fail.
		 */
		public static function requireEvent(testCase:Object, dispatcher:EventDispatcher, eventName:String, timeout:int):void
		{
			handleEvent(testCase, dispatcher, eventName, null, timeout);
		}
		
		/**
		 * Similar to <code>requireEvent()</code>, requires an event to be
		 * dispatched for the test to pass, but the arguments are also passed to
		 * a custom event handler that may perform additional checks.
		 */
		public static function handleEvent(testCase:Object, dispatcher:EventDispatcher, eventName:String, eventHandler:Function, timeout:int):void
		{
			var eventDispatched:Boolean = false;
			function handleDispatch(...rest:Array):void
			{
				eventDispatched = true;
				if(eventHandler != null)
				{
					eventHandler.apply(null, rest);
				}
			}
			dispatcher.addEventListener(eventName, handleDispatch);
			var handler:IAsyncHandler = AsyncLocator.getAsyncHandlerForTest(testCase);
			scheduleEventCheck(handler, function():void
			{
				dispatcher.removeEventListener(eventName, handleDispatch);
				if(!eventDispatched)
				{
					Assert.fail("Timeout occurred before expected event: " + eventName);
				}
			}, timeout, function():void { dispatcher.removeEventListener(eventName, handleDispatch); });
		}
		
		/**
		 * If an event is dispatched within the specified delay, the test case
		 * will fail.
		 */
		public static function failOnEvent(testCase:Object, dispatcher:EventDispatcher, eventName:String, timeout:int):void
		{
			var savedEvent:Event = null;
			var eventDispatched:Boolean = false;
			function handleDispatch(event:Event, ...rest:Array):void
			{
				savedEvent = event;
				eventDispatched = true;
			}
			dispatcher.addEventListener(eventName, handleDispatch);
			var handler:IAsyncHandler = AsyncLocator.getAsyncHandlerForTest(testCase);
			scheduleEventCheck(handler, function():void
			{
				dispatcher.removeEventListener(eventName, handleDispatch);
				if(eventDispatched)
				{
					var message:String = "Unexpected event " + eventName + "dispatched";
					if(savedEvent != null)
					{
						message += " " + String(savedEvent);
					}
					Assert.fail(message);
				}
			}, timeout, function():void { dispatcher.removeEventListener(eventName, handleDispatch); });
		}

		private static function scheduleEventCheck(handler:IAsyncHandler, callback:Function, timeout:int, cleanup:Function):void
		{
			var cleanupHandler:IAsyncCleanupHandler = handler as IAsyncCleanupHandler;
			if(cleanupHandler)
			{
				cleanupHandler.asyncHandlerWithCleanup(callback, timeout, cleanup);
			}
			else
			{
				handler.asyncHandler(callback, timeout);
			}
		}
	}
}