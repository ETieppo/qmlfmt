pragma Singleton
import QtQuick 2.15
import "x.js" as X

@Deprecated {
    reason: "no"
}
Item {
    id: root;
    width: 10

    enum Mode { A, B = 2 }
    property list<Item> kids: [Item {}, Rectangle { color: "red" }]
    property var o: { "a": 1, b: [1, 2] }
    property var e: ({})
    Behavior on x { NumberAnimation { duration: 100 } }

    // keep   this  comment
    onXChanged: {
        if (a) { return } else if (b) c()
        else
            d()
        switch (x) {
        // about one
        case 1: foo(); break
        case 2: { z() }
        default:
            bar()
            baz()
        }
        const f = function (a) { return -a - -b + +c - --d }
        a.then(x => { y() })
            .then(x => x + 1)
        for (const a of list)
            if (a)
                b()
            else
                c()
        const r = x / 2 / 3, re = /a  [/]b/g.test(s)
        const t = `a  ${ {a:1}["a"]+`x  ${y}` }  b`
        i++
        ++j
        const { p, ...q } = z
        do { x() } while (y)
        return
    }
    /* multi
     line */
    function f(a: int, b): string {
        for (;;) {}
    }
    width: cond ? a : b
    height: foo
        ? 1
        : 2
    text: "it's  // not a comment" + 'and "neither"  /* this */'
    component Foo: Item {
        property int x: 1
    }
}
