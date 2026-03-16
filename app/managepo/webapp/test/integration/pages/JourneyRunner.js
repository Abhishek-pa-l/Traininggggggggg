sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"ap/po/managepo/test/integration/pages/POsList",
	"ap/po/managepo/test/integration/pages/POsObjectPage",
	"ap/po/managepo/test/integration/pages/POItemsObjectPage"
], function (JourneyRunner, POsList, POsObjectPage, POItemsObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('ap/po/managepo') + '/test/flpSandbox.html#appomanagepo-tile',
        pages: {
			onThePOsList: POsList,
			onThePOsObjectPage: POsObjectPage,
			onThePOItemsObjectPage: POItemsObjectPage
        },
        async: true
    });

    return runner;
});

