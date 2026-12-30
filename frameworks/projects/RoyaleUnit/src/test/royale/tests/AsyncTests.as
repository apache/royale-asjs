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
package tests
{
	import org.apache.royale.events.Event;
	import org.apache.royale.test.Assert;
	import org.apache.royale.test.runners.MetadataRunner;
	import org.apache.royale.test.runners.notification.RunNotifier;
	import org.apache.royale.test.runners.notification.IRunListener;
	import org.apache.royale.test.async.Async;

	public class AsyncTests
	{
		private var _runner:MetadataRunner;

		private function assertAfter(assertions:Function, delay:int):void
		{
			var done:(error?:Error)=>void = Async.createCompletion(this);
			Async.delayCall(this, function():void
			{
				try
				{
					assertions();
					done();
				}
				catch(error:Error)
				{
					done(error);
				}
			}, delay);
		}

		[Before]
		public function setUp():void
		{
		}

		[After]
		public function tearDown():void
		{
			_runner = null;
		}

		[Test]
		public function testRunNotFinishedAfterAsyncTest():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncFixture);
			_runner.run(notifier);
			Assert.assertTrue(listener.runStarted);
			Assert.assertFalse(listener.runFinished);
			//we can't check finished count because the order of tests cannot be
			//determined. the async test may be run first.
			Assert.assertStrictlyEquals(listener.failureCount, 0);
			Assert.assertStrictlyEquals(listener.ignoreCount, 0);
			Assert.assertTrue(listener.active.indexOf("AsyncTests::AsyncFixture.test2") > 0);
			_runner.pleaseStop();
		}

		[Test(async)]
		public function testRunFinishesAsynchronously():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runStarted);
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.finishedCount, 2);
				Assert.assertStrictlyEquals(listener.failureCount, 0);
				Assert.assertStrictlyEquals(listener.ignoreCount, 0);
				Assert.assertNull(listener.active);
				Assert.assertTrue(listener.result.successful);
			}, 400);
		}

		[Test]
		public function testAsyncTestWithSynchronousFail():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncFailFixture);
			_runner.run(notifier);
			Assert.assertTrue(listener.runStarted);
			Assert.assertTrue(listener.runFinished);
			Assert.assertStrictlyEquals(listener.finishedCount, 1);
			Assert.assertStrictlyEquals(listener.failureCount, 1);
			Assert.assertStrictlyEquals(listener.ignoreCount, 0);
			Assert.assertNull(listener.active);
			Assert.assertFalse(listener.result.successful);
		}

		[Test(async)]
		public function testAsyncTestWithFailInsideDelayCall():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncFailWithDelayCallFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runStarted);
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.finishedCount, 1);
				Assert.assertStrictlyEquals(listener.failureCount, 1);
				Assert.assertStrictlyEquals(listener.ignoreCount, 0);
				Assert.assertNull(listener.active);
				Assert.assertFalse(listener.result.successful);
			}, 400);
		}

		[Test(async)]
		public function testAsyncTestFinishesWithFailOnEventAndNoDispatch():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncFailOnEventWithoutDispatchFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runStarted);
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.finishedCount, 1);
				Assert.assertStrictlyEquals(listener.failureCount, 0);
				Assert.assertStrictlyEquals(listener.ignoreCount, 0);
				Assert.assertNull(listener.active);
				Assert.assertTrue(listener.result.successful);
			}, 400);
		}

		[Test(async)]
		public function testAsyncTestFailsWithFailOnEventAndDispatch():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncFailOnEventWithDispatchFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runStarted);
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.finishedCount, 1);
				Assert.assertStrictlyEquals(listener.failureCount, 1);
				Assert.assertTrue(listener.result.failures[0].message.indexOf("Unexpected event " + Event.CHANGE) >= 0);
				Assert.assertStrictlyEquals(listener.ignoreCount, 0);
				Assert.assertNull(listener.active);
				Assert.assertFalse(listener.result.successful);
			}, 400);
		}

		[Test(async)]
		public function testAsyncTestFinishesWithRequireEventAndDispatch():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncRequireEventWithDispatchFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runStarted);
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.finishedCount, 1);
				Assert.assertStrictlyEquals(listener.failureCount, 0);
				Assert.assertStrictlyEquals(listener.ignoreCount, 0);
				Assert.assertNull(listener.active);
				Assert.assertTrue(listener.result.successful);
			}, 400);
		}

		[Test(async)]
		public function testAsyncTestFailsWithRequireEventAndNoDispatch():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncRequireEventWithoutDispatchFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runStarted);
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.finishedCount, 1);
				Assert.assertStrictlyEquals(listener.failureCount, 1);
				Assert.assertStrictlyEquals(listener.ignoreCount, 0);
				Assert.assertNull(listener.active);
				Assert.assertFalse(listener.result.successful);
			}, 400);
		}

		[Test(async)]
		public function testTimeoutRemovesPendingEventListeners():void
		{
			AsyncEventCleanupFixture.reset();
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncEventTimeoutFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.failureCount, 1);
				Assert.assertTrue(listener.result.failures[0].message.indexOf("timeout") >= 0);
				AsyncEventCleanupFixture.assertRemoved();
			}, 200);
		}

		[Test]
		public function testSynchronousFailureRemovesPendingEventListeners():void
		{
			AsyncEventCleanupFixture.reset();
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncEventThrowFixture);
			_runner.run(notifier);
			Assert.assertTrue(listener.runFinished);
			Assert.assertStrictlyEquals(listener.failureCount, 1);
			Assert.assertStrictlyEquals(listener.result.failures[0].message, "synchronous failure");
			AsyncEventCleanupFixture.assertRemoved();
		}

		[Test(async)]
		public function testExplicitCompletionFinishesBeforeTimeout():void
		{
			AsyncCompletionFixture.afterCount = 0;
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncCompletionFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runFinished);
				Assert.assertTrue(listener.result.successful);
				Assert.assertStrictlyEquals(listener.finishedCount, 1);
				Assert.assertStrictlyEquals(AsyncCompletionFixture.afterCount, 1);
			}, 200);
		}

		[Test(async)]
		public function testExplicitCompletionReportsFailure():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncCompletionFailureFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runFinished);
				Assert.assertFalse(listener.result.successful);
				Assert.assertStrictlyEquals(listener.failureCount, 1);
				Assert.assertStrictlyEquals(listener.result.failures[0].message, "completion failure");
			}, 200);
		}

		[Test(async)]
		public function testMissingExplicitCompletionTimesOut():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncCompletionTimeoutFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.failureCount, 1);
				Assert.assertTrue(listener.result.failures[0].message.indexOf("timeout") >= 0);
			}, 200);
		}

		[Test(async)]
		public function testCompletionWaitsForExistingDelayedChecks():void
		{
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncCompletionDelayedFailureFixture);
			_runner.run(notifier);
			Async.delayCall(this, function():void
			{
				Assert.assertFalse(listener.runFinished);
			}, 20);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.failureCount, 1);
				Assert.assertStrictlyEquals(listener.result.failures[0].message, "delayed failure");
			}, 200);
		}

		[Test(async)]
		public function testThrowAfterCompletionStillFailsAndRunsTeardown():void
		{
			AsyncCompletionThrowFixture.afterCount = 0;
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncCompletionThrowFixture);
			_runner.run(notifier);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runFinished);
				Assert.assertStrictlyEquals(listener.failureCount, 1);
				Assert.assertStrictlyEquals(listener.result.failures[0].message, "throw after completion");
				Assert.assertStrictlyEquals(AsyncCompletionThrowFixture.afterCount, 1);
			}, 200);
		}

		[Test(async)]
		public function testLateCompletionDoesNotFinishNextTest():void
		{
			AsyncCompletionStaleFixture.started = 0;
			var notifier:RunNotifier = new RunNotifier();
			var listener:AsyncListener = new AsyncListener();
			notifier.addListener(listener);
			_runner = new MetadataRunner(AsyncCompletionStaleFixture);
			_runner.run(notifier);
			Async.delayCall(this, function():void
			{
				Assert.assertFalse(listener.runFinished);
			}, 20);
			assertAfter(function():void
			{
				Assert.assertTrue(listener.runFinished);
				Assert.assertTrue(listener.result.successful);
				Assert.assertStrictlyEquals(listener.finishedCount, 2);
			}, 200);
		}
	}
}

import org.apache.royale.test.runners.notification.IRunListener;
import org.apache.royale.test.runners.notification.Failure;
import org.apache.royale.test.runners.notification.Result;
import org.apache.royale.test.Assert;
import org.apache.royale.test.async.Async;
import org.apache.royale.events.EventDispatcher;
import org.apache.royale.events.Event;

class AsyncEventCleanupFixture
{
	public static var dispatcher:EventDispatcher;
	public static var calls:int;

	public static function reset():void
	{
		dispatcher = new EventDispatcher();
		calls = 0;
	}

	public static function register(test:Object):void
	{
		Async.handleEvent(test, dispatcher, "handled", function(event:Event):void { calls++; }, 500);
		Async.requireEvent(test, dispatcher, "required", 500);
		Async.failOnEvent(test, dispatcher, "forbidden", 500);
	}

	public static function assertRemoved():void
	{
		Assert.assertFalse(dispatcher.hasEventListener("handled"));
		Assert.assertFalse(dispatcher.hasEventListener("required"));
		Assert.assertFalse(dispatcher.hasEventListener("forbidden"));
		Assert.assertFalse(dispatcher.hasEventListener("completed"));
		dispatcher.dispatchEvent(new Event("handled"));
		dispatcher.dispatchEvent(new Event("required"));
		dispatcher.dispatchEvent(new Event("forbidden"));
		Assert.assertStrictlyEquals(calls, 0);
	}
}

class AsyncEventTimeoutFixture
{
	[Test(async,timeout="50")]
	public function test():void
	{
		AsyncEventCleanupFixture.register(this);
		Async.requireEvent(this, AsyncEventCleanupFixture.dispatcher, "completed", 10);
		AsyncEventCleanupFixture.dispatcher.dispatchEvent(new Event("completed"));
		AsyncEventCleanupFixture.dispatcher.dispatchEvent(new Event("forbidden"));
	}
}

class AsyncEventThrowFixture
{
	[Test(async,timeout="1000")]
	public function test():void
	{
		AsyncEventCleanupFixture.register(this);
		throw new Error("synchronous failure");
	}
}

class AsyncCompletionFixture
{
	public static var afterCount:int;
	[After]
	public function after():void { afterCount++; }
	[Test(async,timeout="1000")]
	public function test():void
	{
		var done:(error?:Error)=>void = Async.createCompletion(this);
		done();
		done(new Error("duplicate completion"));
	}
}

class AsyncCompletionFailureFixture
{
	[Test(async,timeout="1000")]
	public function test():void
	{
		Async.createCompletion(this)(new Error("completion failure"));
	}
}

class AsyncCompletionTimeoutFixture
{
	[Test(async,timeout="100")]
	public function test():void
	{
		Async.createCompletion(this);
	}
}

class AsyncCompletionDelayedFailureFixture
{
	[Test(async,timeout="1000")]
	public function test():void
	{
		var done:(error?:Error)=>void = Async.createCompletion(this);
		Async.delayCall(this, function():void { Assert.fail("delayed failure"); }, 80);
		done();
	}
}

class AsyncCompletionThrowFixture
{
	public static var afterCount:int;
	[After]
	public function after():void { afterCount++; }
	[Test(async,timeout="1000")]
	public function test():void
	{
		Async.createCompletion(this)();
		throw new Error("throw after completion");
	}
}

class AsyncCompletionStaleFixture
{
	public static var started:int;
	private var previous:(error?:Error)=>void;
	[Test(async,timeout="1000")]
	public function first():void { exercise(); }
	[Test(async,timeout="1000")]
	public function second():void { exercise(); }
	private function exercise():void
	{
		started++;
		var done:(error?:Error)=>void = Async.createCompletion(this);
		if(started == 1)
		{
			previous = done;
			done();
		}
		else
		{
			previous(new Error("stale completion"));
			Async.delayCall(this, done, 80);
		}
	}
}

class AsyncFixture
{
	[Test]
	public function test1():void
	{
	}

	[Test(async,timeout="100")]
	public function test2():void
	{
	}
}

class AsyncFailFixture
{
	[Test(async,timeout="100")]
	public function test1():void
	{
		Assert.fail();
	}
}

class AsyncFailWithDelayCallFixture
{
	[Test(async,timeout="200")]
	public function test1():void
	{
		Async.delayCall(this, function():void
		{
			Assert.fail();
		}, 100);
	}
}

class AsyncFailOnEventWithoutDispatchFixture
{
	[Test(async,timeout="200")]
	public function test1():void
	{
		var dispatcher:EventDispatcher = new EventDispatcher();
		Async.failOnEvent(this, dispatcher, Event.CHANGE, 100);
	}
}

class AsyncFailOnEventWithDispatchFixture
{
	[Test(async,timeout="300")]
	public function test1():void
	{
		var dispatcher:EventDispatcher = new EventDispatcher();
		Async.failOnEvent(this, dispatcher, Event.CHANGE, 200);
		Async.delayCall(this, function():void
		{
			dispatcher.dispatchEvent(new Event(Event.CHANGE));
		}, 100);
	}
}

class AsyncRequireEventWithDispatchFixture
{
	[Test(async,timeout="300")]
	public function test1():void
	{
		var dispatcher:EventDispatcher = new EventDispatcher();
		Async.requireEvent(this, dispatcher, Event.CHANGE, 200);
		Async.delayCall(this, function():void
		{
			dispatcher.dispatchEvent(new Event(Event.CHANGE));
		}, 100);
	}
}

class AsyncRequireEventWithoutDispatchFixture
{
	[Test(async,timeout="200")]
	public function test1():void
	{
		var dispatcher:EventDispatcher = new EventDispatcher();
		Async.requireEvent(this, dispatcher, Event.CHANGE, 100);
	}
}

class AsyncListener implements IRunListener
{
	public var runStarted:Boolean = false;
	public var runFinished:Boolean = false;
	public var active:String = null;
	public var finishedCount:int = 0;
	public var failureCount:int = 0;
	public var ignoreCount:int = 0;
	public var result:Result = null;

	public function testStarted(description:String):void
	{
		active = description;
	}

	public function testFinished(description:String):void
	{
		active = null;
		finishedCount++;
	}

	public function testFailure(failure:Failure):void
	{
		failureCount++;
	}

	public function testIgnored(description:String):void
	{
		ignoreCount++;
	}

	public function testRunStarted(description:String):void
	{
		runStarted = true;
	}

	public function testRunFinished(result:Result):void
	{
		this.result = result;
		runFinished = true;
	}
}