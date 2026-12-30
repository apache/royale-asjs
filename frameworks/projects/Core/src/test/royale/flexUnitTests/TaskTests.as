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
package flexUnitTests
{

	import org.apache.royale.test.asserts.*;
	import org.apache.royale.test.async.*;
	import org.apache.royale.functional.*;
	import org.apache.royale.functional.decorator.*;
	import org.apache.royale.test.asserts.assertTrue;
	import org.apache.royale.test.asserts.assertEquals;
	import org.apache.royale.utils.async.promiseToTask;
	import org.apache.royale.utils.async.PromiseTask;
	import org.apache.royale.utils.async.AsyncTask;
	import org.apache.royale.utils.async.taskToPromise;
	import org.apache.royale.test.asserts.assertNotEquals;
	
	public class TaskTests
	{		
			[Before]
			public function setUp():void
			{
			}
			
			[After]
			public function tearDown():void
			{
			}
			
			[BeforeClass]
			public static function setUpBeforeClass():void
			{
			}
			
			[AfterClass]
			public static function tearDownAfterClass():void
			{
			}

			[Test(async,timeout="1000")]
			public function testPromiseToTask():void
			{
				var done:(error?:Error)=>void = Async.createCompletion(this);
				var resolved:Boolean = false;
				var rejected:Boolean = false;
				function finishIfReady():void
				{
					if(resolved && rejected)
						done();
				}

				var resolvePromise:Promise = new Promise(function(resolve:Function, reject:Function):void{
					resolve("resolved");
				});
				var resolvedTask:PromiseTask = promiseToTask(resolvePromise);
				resolvedTask.done(function(task:PromiseTask):void{
					try
					{
						assertTrue(task.completed, "Task should complete");
						assertEquals(task.result, "resolved");
						resolved = true;
						finishIfReady();
					}
					catch(error:Error)
					{
						done(error);
					}
				});
				resolvedTask.run();

				var rejectedPromise:Promise = new Promise(function(resolve:Function, reject:Function):void{
					reject("rejected");
				});
				var rejectedTask:PromiseTask = promiseToTask(rejectedPromise);
				rejectedTask.done(function(task:PromiseTask):void{
					try
					{
						assertTrue(task.failed, "Task should fail");
						assertEquals(task.error, "rejected");
						rejected = true;
						finishIfReady();
					}
					catch(error:Error)
					{
						done(error);
					}
				});
				rejectedTask.run();
			}

			[Test(async,timeout="1000")]
			public function testTaskToPromise():void
			{
				var done:(error?:Error)=>void = Async.createCompletion(this);
				var completeTask:AsyncTask = new CompleteTask();
				var failTask:AsyncTask = new FailTask();
				var promiseFailed:Boolean = false;
				var promiseCompleted:Boolean = false;
				function finishIfReady():void
				{
					if(promiseCompleted && promiseFailed)
						done();
				}
				taskToPromise(completeTask).then(function(result:*):void{
					try
					{
						assertEquals(result, "completed");
						promiseCompleted = true;
						finishIfReady();
					}
					catch(error:Error)
					{
						done(error);
					}
				}, function(error:*):void{
					done(new Error("Completed task unexpectedly rejected: " + error));
				});
				taskToPromise(failTask).then(function(result:*):void{
					done(new Error("Failed task unexpectedly resolved: " + result));
				}, function(error:*):void{
					try
					{
						assertEquals(error, "failed");
						promiseFailed = true;
						finishIfReady();
					}
					catch(assertionError:Error)
					{
						done(assertionError);
					}
				});
				completeTask.run();
				failTask.run();
			}

	}
}
import org.apache.royale.utils.async.AsyncTask;

class CompleteTask extends AsyncTask
{
	public function CompleteTask()
	{
		super();
	}
	override public function run(data:Object=null):void{
		this.data = "completed";
		complete();
	}
}
class FailTask extends AsyncTask
{
	public function FailTask()
	{
		super();
	}
	override public function run(data:Object=null):void{
		this.data = "failed";
		fail();
	}
}