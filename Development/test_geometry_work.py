"""Portable work/ownership regressions against actual installer runtime."""
import unittest
from capture_work_fixture import VM,run,UTIL,ADAPTERS,KINDS

class GeometryFastPathTests(unittest.TestCase):

    def test_select_scalars_nil_and_unsupported_values_preserve_output_without_copy_calls(self):
        b = run("local s={text='Árvíz',number=0,flag=false,func=function()end,thread=coroutine.create(function()end)}\n          Result=NS.U.select(s,{'text','number','flag','missing','func','thread'})\n          assert(Result.text=='Árvíz'and Result.number==0 and Result.flag==false and Result.missing==nil and Result.func==nil and Result.thread==nil)\n        ")
        self.assertEqual(b.v.globals().CopyCalls, 0)

    def test_select_nested_shared_and_cyclic_tables_remain_independent_and_sanitized(self):
        b = run("local child={value=4,func=function()end};child.self=child\n          local s={a=child,b=child};Result=NS.U.select(s,{'a','b'})\n          assert(Result.a~=child and Result.b~=child and Result.a~=Result.b)\n          assert(Result.a.self==nil and Result.a.func==nil and Result.a.value==4)\n          Result.a.value=8;assert(child.value==4 and Result.b.value==4)\n        ")

    def test_duplicate_select_fields_keep_getter_order_and_clear_unsupported_replacements(self):
        b = run("local n=0;local s=setmetatable({},{__index=function(_,k)n=n+1;if n==1 then return 42 elseif n==2 then return function()end else return false end end})\n          Result=NS.U.select(s,{'x','x','y'});assert(n==3 and Result.x==nil and Result.y==false)\n          assert(NS.U.select(false,{'x'})==nil and NS.U.select({},{}))\n        ")

    def test_equal_patch_scalars_and_identical_tables_need_no_deep_equal_calls(self):
        b = run("local child={v=3};Result={x=0,flag=false,child=child}\n          assert(NS.U.patch(Result,{x=0,flag=false,child=child},{'x','flag','child','missing'})==false)\n          assert(Result.child==child)\n        ")
        self.assertEqual(b.v.globals().EqualCalls, 0)

    def test_changed_patch_updates_in_place_and_preserves_unmanaged_fields(self):
        b = run("local child={value=1,remove=2};Result={child=child,x=1,drop=7,unmanaged='keep'}\n          local source={child={value=2,flag=false},x=0}\n          assert(NS.U.patch(Result,source,{'child','x','drop'}))\n          assert(Result.child==child and child.value==2 and child.remove==nil and child.flag==false)\n          assert(Result.x==0 and Result.drop==nil and Result.unmanaged=='keep'and source.child~=child)\n        ")

    def test_distinct_equal_tables_and_equality_metatables_keep_structural_semantics(self):
        b = run("local mt={__eq=function()error('must not use table equality metamethod')end}\n          local child=setmetatable({v=1},mt);Result={child=child}\n          assert(not NS.U.patch(Result,{child=setmetatable({v=1},mt)},{'child'}))\n          assert(Result.child==child and NS.U.patch(Result,{child=setmetatable({v=2},mt)},{'child'}))\n          assert(rawequal(Result.child,child)and child.v==2)\n        ")

    def test_raw_patch_lookup_and_changed_value_getter_errors_keep_original_identity(self):
        util = UTIL
        vm = VM(ADAPTERS, util)
        vm.run("local token={};local reads=0\n              local source=setmetatable({x=2},{__index=function()reads=reads+1;error(token)end})\n              local target=setmetatable({},{__index=function()error('raw target lookup expected')end})\n              assert(not NS.U.patch(target,source,{'missing'})and reads==0)\n              local tricky=setmetatable({x=2},{__index=function()return 0 end})\n              assert(NS.U.patch(target,tricky,{'x'})and target.x==2)\n              local values={'first',function()end};local n=0;local dynamic=setmetatable({},{__index=function()n=n+1;return values[n]end})\n              local out=NS.U.select(dynamic,{'x','x'});assert(out.x==nil and n==2)\n              local bad=setmetatable({},{__index=function()error(token)end})\n              local ok,err=pcall(NS.U.select,bad,{'x'});assert(not ok and err==token)\n              ok,err=pcall(NS.U.patch,{x=1},bad,{'x'});assert(not ok and err==token)\n            ")

if __name__=="__main__":unittest.main()
