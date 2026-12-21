<?php

namespace App\Action\Modules\Reports\Payments;

use App\Attribute\ModuleAttribute;
use App\Repository\Modules\Reports\ReportsRepository;
use App\Response\Base\BaseResponse;
use App\Services\Module\ModulesService;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\Routing\Attribute\Route;

#[Route("/module/reports/payments/top", name: "module.reports.payments.top")]
#[ModuleAttribute(values: ["name" => ModulesService::MODULE_NAME_REPORTS])]
class TopPaymentAction extends AbstractController {

    public function __construct(
        private readonly ReportsRepository $reportsRepository,
    ) {
    }

    /**
     * @param Request $request
     *
     * @return JsonResponse
     * @throws \DateMalformedStringException
     * @throws \Doctrine\DBAL\Exception
     */
    #[Route("/all", name: "get_all", methods: [Request::METHOD_GET])]
    public function getAll(Request $request): JsonResponse
    {
        $limit = $request->query->getInt('limit', 2);

        $yearsData  = $this->reportsRepository->fetchYearsTopEntries($limit);

        $response = BaseResponse::buildOkResponse();
        $response->setAllRecordsData($yearsData);

        return $response->toJsonResponse();
    }

}