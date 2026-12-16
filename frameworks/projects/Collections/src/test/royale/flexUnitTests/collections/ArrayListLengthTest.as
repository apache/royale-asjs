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
package flexUnitTests.collections
{
    import org.apache.royale.test.asserts.*;

    import org.apache.royale.collections.ArrayList;
    import org.apache.royale.events.Event;

    /**
     * ArrayList's length is [Bindable("lengthChanged")], so every change to the length must
     * dispatch lengthChanged, or bindings to it (e.g. {list.length > 0}) go stale.
     * (removeAll() used to dispatch only ALL_ITEMS_REMOVED, and setting source only
     * COLLECTION_CHANGED.)
     *
     * @royalesuppresspublicvarwarning
     */
    public class ArrayListLengthTest
    {
        private var lengthChanges:int;

        [Before]
        public function setUp():void
        {
            this.lengthChanges = 0;
        }

        private function listen(list:ArrayList):ArrayList
        {
            list.addEventListener("lengthChanged", this.lengthChangedHandler);
            return list;
        }

        private function lengthChangedHandler(event:Event):void
        {
            this.lengthChanges++;
        }

        [Test]
        public function testAddItem():void
        {
            var list:ArrayList = this.listen(new ArrayList(['a']));

            list.addItem('b');

            assertEquals(1, this.lengthChanges, 'lengthChanged after addItem');
        }

        [Test]
        public function testRemoveItemAt():void
        {
            var list:ArrayList = this.listen(new ArrayList(['a', 'b']));

            list.removeItemAt(0);

            assertEquals(1, this.lengthChanges, 'lengthChanged after removeItemAt');
        }

        [Test]
        public function testRemoveAll():void
        {
            var list:ArrayList = this.listen(new ArrayList(['a', 'b', 'c']));

            list.removeAll();

            assertEquals(0, list.length, 'list is empty');
            assertEquals(1, this.lengthChanges, 'lengthChanged after removeAll');
        }

        [Test]
        public function testSetSource():void
        {
            var list:ArrayList = this.listen(new ArrayList(['a']));

            list.source = ['a', 'b', 'c'];

            assertEquals(3, list.length, 'the new source\'s length');
            assertEquals(1, this.lengthChanges, 'lengthChanged after setting a longer source');
        }

        [Test]
        public function testSetNullSource():void
        {
            var list:ArrayList = this.listen(new ArrayList(['a', 'b']));

            list.source = null;

            assertEquals(0, list.length, 'a null source is empty');
            assertEquals(1, this.lengthChanges, 'lengthChanged after setting a null source');
        }

        [Test]
        public function testSetSourceOfSameLength():void
        {
            var list:ArrayList = this.listen(new ArrayList(['a', 'b']));

            list.source = ['c', 'd'];

            assertEquals(0, this.lengthChanges, 'no lengthChanged when the length is the same');
        }

        [Test]
        public function testRemoveAllWhenEmpty():void
        {
            var list:ArrayList = this.listen(new ArrayList());

            list.removeAll();

            assertEquals(0, this.lengthChanges, 'no lengthChanged when nothing was removed');
        }
    }
}
